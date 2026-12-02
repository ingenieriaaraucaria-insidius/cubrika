#!/usr/bin/env python3
"""
CUBRIKA — Robot diario de UF oficial y precios de mercado (Etapa 4)
- Obtiene UF oficial del día (SII -> findic.cl -> mindicador.cl) y la guarda en Supabase.
- Consulta fuentes web activas en public.insumo_fuentes.
- Normaliza a precio neto unitario CLP (IVA + divisor_formato).
- Filtra outliers con banda Mediana +/-35% y elige el máximo conservador.
- Reajusta por UF todos los demás insumos (MO, Equipos, Subcontratos y materiales sin fuente web OK).
"""

import json
import os
import re
import statistics
import sys
import time
from datetime import datetime, timedelta, timezone

import requests
from bs4 import BeautifulSoup

try:
    from zoneinfo import ZoneInfo

    TZ_CHILE = ZoneInfo("America/Santiago")
except Exception:
    TZ_CHILE = timezone(timedelta(hours=-3))

SUPABASE_URL = os.environ.get("SUPABASE_URL", "").strip().rstrip("/")
SUPABASE_SERVICE_ROLE_KEY = os.environ.get("SUPABASE_SERVICE_ROLE_KEY", "").strip()

IVA_FACTOR = 1.19
BANDA_MEDIANA_MIN = 0.65  # -35% sobre mediana
BANDA_MEDIANA_MAX = 1.35  # +35% sobre mediana
BANDA_UNICO_MIN = 0.55    # guarda anti-error cuando solo responde 1 proveedor
BANDA_UNICO_MAX = 1.45

HEADERS_WEB = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
        "AppleWebKit/537.36 (KHTML, like Gecko) "
        "Chrome/131.0.0.0 Safari/537.36"
    ),
    "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
    "Accept-Language": "es-CL,es;q=0.9",
    "Cache-Control": "no-cache",
}


# =====================================================================
# 1. CLIENTE SUPABASE REST (SERVICE ROLE)
# =====================================================================

def _sb_headers(extra=None):
    h = {
        "apikey": SUPABASE_SERVICE_ROLE_KEY,
        "Authorization": f"Bearer {SUPABASE_SERVICE_ROLE_KEY}",
        "Content-Type": "application/json",
        "Accept": "application/json",
        "Accept-Profile": "public",
        "Content-Profile": "public",
    }
    if extra:
        h.update(extra)
    return h


def sb_get_all(tabla, query="select=*"):
    page_size = 1000
    offset = 0
    filas = []
    while True:
        url = f"{SUPABASE_URL}/rest/v1/{tabla}?{query}"
        headers = _sb_headers({"Range": f"{offset}-{offset + page_size - 1}"})
        res = requests.get(url, headers=headers, timeout=25)
        if not (200 <= res.status_code < 300):
            raise RuntimeError(f"Error GET {tabla} ({res.status_code}): {res.text}")
        lote = res.json()
        if not isinstance(lote, list):
            break
        filas.extend(lote)
        if len(lote) < page_size:
            break
        offset += page_size
    return filas


def sb_upsert(tabla, payload, on_conflict):
    url = f"{SUPABASE_URL}/rest/v1/{tabla}?on_conflict={on_conflict}"
    headers = _sb_headers({"Prefer": "resolution=merge-duplicates,return=minimal"})
    res = requests.post(url, headers=headers, json=payload, timeout=25)
    if not (200 <= res.status_code < 300):
        raise RuntimeError(f"Error UPSERT {tabla} ({res.status_code}): {res.text}")


def sb_patch(tabla, filtro_query, payload):
    url = f"{SUPABASE_URL}/rest/v1/{tabla}?{filtro_query}"
    headers = _sb_headers({"Prefer": "return=minimal"})
    res = requests.patch(url, headers=headers, json=payload, timeout=25)
    if not (200 <= res.status_code < 300):
        raise RuntimeError(f"Error PATCH {tabla} ({res.status_code}): {res.text}")


# =====================================================================
# 2. OBTENCIÓN UF OFICIAL (SII -> FINDIC -> MINDICADOR)
# =====================================================================

def _parse_numero_cl(texto):
    limpio = re.sub(r"[^\d,\.]", "", texto or "").strip()
    if not limpio:
        return None
    if "," in limpio:
        limpio = limpio.replace(".", "").replace(",", ".")
    elif limpio.count(".") > 1:
        limpio = limpio.replace(".", "")
    elif "." in limpio:
        partes = limpio.split(".")
        if len(partes[-1]) == 3:
            limpio = limpio.replace(".", "")
    try:
        return float(limpio)
    except ValueError:
        return None


def obtener_uf_sii(hoy):
    """Lee la tabla anual oficial publicada por el SII de Chile."""
    url = f"https://www.sii.cl/valores_y_fechas/uf/uf{hoy.year}.htm"
    res = requests.get(url, headers=HEADERS_WEB, timeout=15)
    if res.status_code != 200:
        return None

    res.encoding = res.apparent_encoding or "utf-8"
    soup = BeautifulSoup(res.text, "html.parser")
    tabla = soup.find("table", id="table_export")
    if not tabla:
        return None

    tbody = tabla.find("tbody") or tabla
    for tr in tbody.find_all("tr"):
        celdas = tr.find_all(["th", "td"])
        if len(celdas) < hoy.month + 1:
            continue
        dia_txt = celdas[0].get_text(strip=True)
        if dia_txt.isdigit() and int(dia_txt) == hoy.day:
            val_txt = celdas[hoy.month].get_text(strip=True)
            val = _parse_numero_cl(val_txt)
            if val and val > 10000:
                return val, "SII Oficial"
    return None


def obtener_uf_api(url_base, nombre_fuente, hoy):
    fecha_ddmmyyyy = hoy.strftime("%d-%m-%Y")
    fecha_iso = hoy.strftime("%Y-%m-%d")
    res = requests.get(
        f"{url_base}/{fecha_ddmmyyyy}",
        headers={"Accept": "application/json", "User-Agent": "CubrikaRobot/1.0"},
        timeout=15,
    )
    if res.status_code != 200:
        return None
    data = res.json()
    serie = data.get("serie", []) if isinstance(data, dict) else []
    for item in serie:
        f_item = str(item.get("fecha", ""))[:10]
        val = item.get("valor")
        if f_item == fecha_iso and isinstance(val, (int, float)) and val > 10000:
            return float(val), nombre_fuente
    if serie:
        val = serie[0].get("valor")
        if isinstance(val, (int, float)) and val > 10000:
            return float(val), nombre_fuente
    return None


def obtener_uf_oficial(hoy):
    intentos = [
        lambda: obtener_uf_sii(hoy),
        lambda: obtener_uf_api("https://findic.cl/api/uf", "findic.cl", hoy),
        lambda: obtener_uf_api("https://mindicador.cl/api/uf", "mindicador.cl", hoy),
    ]
    for fn in intentos:
        try:
            r = fn()
            if r is not None:
                return r
        except Exception as e:
            print(f"[UF] Aviso en fuente: {e}")

    # Respaldo final: último registro en indicadores_uf de Supabase
    ultimas = sb_get_all("indicadores_uf", "select=fecha,valor_uf,fuente&order=fecha.desc&limit=1")
    if ultimas:
        val = float(ultimas[0]["valor_uf"])
        if val > 10000:
            return val, f"Respaldo Supabase ({ultimas[0]['fecha']})"

    raise RuntimeError("No fue posible obtener la UF oficial desde ninguna fuente.")


# =====================================================================
# 3. EXTRACTOR DE PRECIOS DESDE URLs DE FERRETERÍAS CHILENAS
# =====================================================================

def _validar_precio_clp(valor):
    if valor is None:
        return None
    try:
        num = int(round(float(valor)))
    except (TypeError, ValueError):
        return None
    if 50 <= num <= 50_000_000:
        return num
    return None


def _buscar_precio_en_json(obj):
    """Recorre objetos JSON-LD / Offers buscando precio de producto."""
    if isinstance(obj, list):
        for elem in obj:
            p = _buscar_precio_en_json(elem)
            if p:
                return p
        return None

    if not isinstance(obj, dict):
        return None

    if "offers" in obj:
        p = _buscar_precio_en_json(obj["offers"])
        if p:
            return p

    for clave in ("price", "lowPrice", "sellingPrice", "spotPrice", "internetPrice", "eventPrice"):
        if clave in obj and obj[clave] is not None:
            raw = obj[clave]
            if isinstance(raw, (int, float)):
                # VTEX a veces entrega precios multiplicados por 100 solo si hay centavos; en CLP suele ser entero directo
                p = _validar_precio_clp(raw)
                if p:
                    return p
            elif isinstance(raw, str):
                p = _validar_precio_clp(_parse_numero_cl(raw))
                if p:
                    return p

    for clave in ("@graph", "mainEntity", "product", "itemOffered"):
        if clave in obj:
            p = _buscar_precio_en_json(obj[clave])
            if p:
                return p

    return None


def extraer_precio_bruto_url(url):
    res = requests.get(url, headers=HEADERS_WEB, timeout=20, allow_redirects=True)
    if res.status_code != 200:
        raise RuntimeError(f"HTTP {res.status_code}")

    html = res.text
    soup = BeautifulSoup(html, "html.parser")

    # 1. JSON-LD estándar (Schema.org Product/Offer)
    for script in soup.find_all("script", attrs={"type": "application/ld+json"}):
        raw_json = script.string or script.get_text()
        if not raw_json:
            continue
        try:
            data = json.loads(raw_json.strip())
            precio = _buscar_precio_en_json(data)
            if precio:
                return precio
        except Exception:
            continue

    # 2. Metatags estándar (OpenGraph / Microdata)
    meta_selectores = [
        {"property": "product:price:amount"},
        {"property": "og:price:amount"},
        {"name": "twitter:data1"},
        {"itemprop": "price"},
    ]
    for attrs in meta_selectores:
        tag = soup.find(["meta", "span", "div"], attrs=attrs)
        if tag:
            val_str = tag.get("content") or tag.get_text(strip=True)
            precio = _validar_precio_clp(_parse_numero_cl(val_str))
            if precio:
                return precio

    # 3. JSON embebido típico en e-commerce chilenos (Next.js / VTEX / Magento)
    patrones = [
        r'"(?:eventPrice|internetPrice|normalPrice|sellingPrice|spotPrice|Price)"\s*:\s*"?(\d{2,8}(?:[.,]\d{1,3})?)"?',
        r'"price"\s*:\s*"?(\d{2,8})"?\s*,\s*"priceCurrency"\s*:\s*"CLP"',
        r'"priceCurrency"\s*:\s*"CLP"\s*,\s*"price"\s*:\s*"?(\d{2,8})"?',
    ]
    for pat in patrones:
        m = re.search(pat, html)
        if m:
            precio = _validar_precio_clp(_parse_numero_cl(m.group(1)))
            if precio:
                return precio

    raise RuntimeError("No se encontró patrón de precio en el HTML (posible bloqueo anti-bot o cambio de layout).")


# =====================================================================
# 4. PIPELINE PRINCIPAL
# =====================================================================

def main():
    if not SUPABASE_URL or not SUPABASE_SERVICE_ROLE_KEY:
        print("ERROR: Faltan variables de entorno SUPABASE_URL y/o SUPABASE_SERVICE_ROLE_KEY.")
        sys.exit(1)

    ahora = datetime.now(TZ_CHILE)
    fecha_iso = ahora.strftime("%Y-%m-%d")
    ahora_iso = ahora.isoformat()

    print(f"=== CUBRIKA ROBOT DIARIO ({ahora.strftime('%d/%m/%Y %H:%M')} Chile) ===")

    # 1. UF oficial del día
    uf_hoy, uf_fuente = obtener_uf_oficial(ahora)
    print(f"[UF] {fecha_iso}: ${uf_hoy:,.2f} (fuente: {uf_fuente})")
    sb_upsert(
        "indicadores_uf",
        {
            "fecha": fecha_iso,
            "valor_uf": round(uf_hoy, 2),
            "fuente": uf_fuente,
            "updated_at": ahora_iso,
        },
        on_conflict="fecha",
    )

    # 2. Leer catálogo de insumos y fuentes web activas
    insumos = sb_get_all(
        "insumos",
        "select=codigo,nombre,tipo,precio_neto,precio_base_clp,uf_referencia,fuente_precio",
    )
    insumos_por_codigo = {i["codigo"]: i for i in insumos}

    fuentes = sb_get_all(
        "insumo_fuentes",
        "select=id,insumo_codigo,proveedor,url,divisor_formato,precio_incluye_iva,activo&activo=eq.true",
    )
    print(f"[DB] Insumos: {len(insumos)} | Fuentes web activas: {len(fuentes)}")

    # 3. Consultar fuentes web agrupadas por insumo
    resultados_por_insumo = {}
    stats = {"ok": 0, "outlier": 0, "error": 0, "web_actualizados": 0, "uf_actualizados": 0}

    for f in fuentes:
        fid = f["id"]
        icod = f["insumo_codigo"]
        url = (f.get("url") or "").strip()
        prov = f.get("proveedor", "Web")
        divisor = float(f.get("divisor_formato") or 1.0)
        incluye_iva = bool(f.get("precio_incluye_iva", True))

        if not url.startswith("http"):
            sb_patch("insumo_fuentes", f"id=eq.{fid}", {"estado": "ERROR", "ultima_revision": ahora_iso})
            stats["error"] += 1
            continue

        try:
            precio_bruto = extraer_precio_bruto_url(url)
            precio_neto_envase = (precio_bruto / IVA_FACTOR) if incluye_iva else float(precio_bruto)
            precio_neto_unit = max(1, int(round(precio_neto_envase / divisor)))

            resultados_por_insumo.setdefault(icod, []).append(
                {
                    "id": fid,
                    "proveedor": prov,
                    "bruto": precio_bruto,
                    "neto_unit": precio_neto_unit,
                }
            )
            print(f"  [WEB] {icod} ({prov}): bruto=${precio_bruto:,} -> neto_unit=${precio_neto_unit:,}")
        except Exception as e:
            print(f"  [ERR] {icod} ({prov}): {e}")
            sb_patch(
                "insumo_fuentes",
                f"id=eq.{fid}",
                {"estado": "ERROR", "ultima_revision": ahora_iso},
            )
            stats["error"] += 1

        # Pausa breve para no saturar servidores de proveedores
        time.sleep(0.8)

    # 4. Filtro estadístico anti-outliers (Mediana +/-35% + máximo conservador)
    codigos_con_web_ok = set()

    for icod, lecturas in resultados_por_insumo.items():
        insumo = insumos_por_codigo.get(icod)
        if not insumo:
            continue

        precio_base = float(insumo.get("precio_base_clp") or 0)
        uf_ref = float(insumo.get("uf_referencia") or 0)
        ref_uf = round(precio_base * (uf_hoy / uf_ref)) if (precio_base > 0 and uf_ref > 10000) else None

        sobrevivientes = []

        if len(lecturas) >= 2:
            mediana = statistics.median([x["neto_unit"] for x in lecturas])
            lim_inf = mediana * BANDA_MEDIANA_MIN
            lim_sup = mediana * BANDA_MEDIANA_MAX

            for lec in lecturas:
                es_valido = lim_inf <= lec["neto_unit"] <= lim_sup
                estado = "OK" if es_valido else "OUTLIER"
                if es_valido:
                    sobrevivientes.append(lec["neto_unit"])
                    stats["ok"] += 1
                else:
                    stats["outlier"] += 1
                    print(
                        f"  [OUTLIER] {icod} ({lec['proveedor']}): ${lec['neto_unit']:,} "
                        f"fuera de [{lim_inf:,.0f} - {lim_sup:,.0f}] (mediana=${mediana:,.0f})"
                    )
                sb_patch(
                    "insumo_fuentes",
                    f"id=eq.{lec['id']}",
                    {
                        "ultimo_precio_bruto": lec["bruto"],
                        "ultimo_precio_neto_unit": lec["neto_unit"],
                        "estado": estado,
                        "ultima_revision": ahora_iso,
                    },
                )
        else:
            # 1 sola lectura: valida contra referencia UF (+/-45%) para evitar errores de formato/empaque
            lec = lecturas[0]
            es_valido = True
            if ref_uf and ref_uf > 0:
                es_valido = (ref_uf * BANDA_UNICO_MIN) <= lec["neto_unit"] <= (ref_uf * BANDA_UNICO_MAX)

            estado = "OK" if es_valido else "OUTLIER"
            if es_valido:
                sobrevivientes.append(lec["neto_unit"])
                stats["ok"] += 1
            else:
                stats["outlier"] += 1
                print(
                    f"  [OUTLIER-1] {icod} ({lec['proveedor']}): ${lec['neto_unit']:,} "
                    f"muy lejos de ref UF=${ref_uf:,}. Se conserva respaldo UF."
                )

            sb_patch(
                "insumo_fuentes",
                f"id=eq.{lec['id']}",
                {
                    "ultimo_precio_bruto": lec["bruto"],
                    "ultimo_precio_neto_unit": lec["neto_unit"],
                    "estado": estado,
                    "ultima_revision": ahora_iso,
                },
            )

        if sobrevivientes:
            precio_elegido = max(sobrevivientes)
            sb_patch(
                "insumos",
                f"codigo=eq.{icod}",
                {
                    "precio_neto": precio_elegido,
                    "fuente_precio": "WEB_MEDIANA",
                    "updated_at": ahora_iso,
                },
            )
            codigos_con_web_ok.add(icod)
            stats["web_actualizados"] += 1
            print(f"  [APLICADO WEB] {icod} -> ${precio_elegido:,} neto")

    # 5. Reajuste por UF para todos los insumos sin precio web válido hoy
    for ins in insumos:
        icod = ins["codigo"]
        if icod in codigos_con_web_ok:
            continue

        precio_base = float(ins.get("precio_base_clp") or 0)
        uf_ref = float(ins.get("uf_referencia") or 0)
        if precio_base <= 0 or uf_ref <= 10000:
            continue

        nuevo_neto = int(round(precio_base * (uf_hoy / uf_ref)))
        if nuevo_neto != ins.get("precio_neto") or ins.get("fuente_precio") != "UF":
            sb_patch(
                "insumos",
                f"codigo=eq.{icod}",
                {
                    "precio_neto": nuevo_neto,
                    "fuente_precio": "UF",
                    "updated_at": ahora_iso,
                },
            )
            stats["uf_actualizados"] += 1

    print("=== RESUMEN FINAL ===")
    print(f"UF vigente registrada: ${uf_hoy:,.2f} ({fecha_iso})")
    print(f"Fuentes web -> OK: {stats['ok']} | OUTLIER: {stats['outlier']} | ERROR: {stats['error']}")
    print(f"Insumos actualizados -> WEB_MEDIANA: {stats['web_actualizados']} | UF: {stats['uf_actualizados']}")


if __name__ == "__main__":
    main()