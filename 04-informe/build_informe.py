from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

doc = Document()
for s in doc.sections:
    s.top_margin = Cm(1.8); s.bottom_margin = Cm(1.8)
    s.left_margin = Cm(2.0); s.right_margin = Cm(2.0)

st = doc.styles['Normal']
st.font.name = 'Calibri'; st.font.size = Pt(9.5)
st.paragraph_format.space_after = Pt(4)
st.paragraph_format.line_spacing = 1.05

def h(text, level=1):
    p = doc.add_heading(text, level=level)
    for r in p.runs:
        r.font.color.rgb = RGBColor(0x1F, 0x3B, 0x57)
        r.font.size = Pt(13 if level == 1 else 11)
    p.paragraph_format.space_before = Pt(8)
    p.paragraph_format.space_after = Pt(3)
    return p

def para(text, bold=False, size=9.5):
    p = doc.add_paragraph()
    r = p.add_run(text); r.bold = bold; r.font.size = Pt(size)
    return p

def bullet(text):
    p = doc.add_paragraph(text, style='List Bullet')
    p.paragraph_format.space_after = Pt(1)
    for r in p.runs: r.font.size = Pt(9.5)
    return p

def fig(path, caption, width=16):
    doc.add_picture(path, width=Cm(width))
    doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
    p = doc.add_paragraph()
    r = p.add_run(caption); r.italic = True; r.font.size = Pt(8)
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_after = Pt(8)
    return p

def shade(cell, color="1F3B57"):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd'); shd.set(qn('w:fill'), color)
    tcPr.append(shd)

def table(headers, rows, widths=None):
    t = doc.add_table(rows=1, cols=len(headers))
    t.style = 'Table Grid'; t.alignment = WD_TABLE_ALIGNMENT.CENTER
    hdr = t.rows[0].cells
    for i, htxt in enumerate(headers):
        hdr[i].text = ''
        p = hdr[i].paragraphs[0]; r = p.add_run(htxt)
        r.bold = True; r.font.size = Pt(8.5); r.font.color.rgb = RGBColor(0xFF,0xFF,0xFF)
        shade(hdr[i])
    for row in rows:
        cells = t.add_row().cells
        for i, val in enumerate(row):
            cells[i].text = ''
            p = cells[i].paragraphs[0]
            r = p.add_run(str(val)); r.font.size = Pt(8.5)
    if widths:
        t.autofit = False
        tblPr = t._tbl.tblPr
        layout = OxmlElement('w:tblLayout')
        layout.set(qn('w:type'), 'fixed')
        tblPr.append(layout)
        grid = t._tbl.tblGrid
        for i, gc in enumerate(grid.findall(qn('w:gridCol'))):
            if i < len(widths):
                gc.set(qn('w:w'), str(int(widths[i] * 567)))
        for row in t.rows:
            for i, w in enumerate(widths):
                row.cells[i].width = Cm(w)
                tcW = row.cells[i]._tc.get_or_add_tcPr().find(qn('w:tcW'))
                if tcW is None:
                    tcW = OxmlElement('w:tcW'); row.cells[i]._tc.get_or_add_tcPr().append(tcW)
                tcW.set(qn('w:type'), 'dxa'); tcW.set(qn('w:w'), str(int(w * 567)))
    return t

# ---------------- Portada ----------------
tp = doc.add_paragraph(); tp.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = tp.add_run('Auditoría y hardening: red inalámbrica, MITM/criptografía\ny seguridad en desarrollo web')
r.bold = True; r.font.size = Pt(17); r.font.color.rgb = RGBColor(0x1F,0x3B,0x57)
sp = doc.add_paragraph(); sp.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = sp.add_run('Proyecto Unidad 2 — Seguridad Informática 2026-2')
r.font.size = Pt(11); r.font.color.rgb = RGBColor(0x44,0x44,0x44)
sp2 = doc.add_paragraph(); sp2.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = sp2.add_run('Mariano Muñoz  ·  Universidad de Talca  ·  Noviembre 2026\nRepositorio: github.com/maruzs/proyecto2-seginf')
r.font.size = Pt(9)

# ---------------- 1. Resumen ----------------
h('1. Resumen ejecutivo')
para('Se auditó un laboratorio propio compuesto por una red inalámbrica de laboratorio, un segmento de red con un gateway y una víctima, y una aplicación web deliberadamente vulnerable (DVWA). El trabajo siguió el ciclo de un pentest profesional: reconocimiento, explotación controlada, evaluación de impacto, remediación y verificación de la remediación.')
para('Los tres riesgos más relevantes son: (1) la red inalámbrica con una contraseña débil, cuya clave se recuperó en 7 segundos a partir de un handshake capturado; (2) la ausencia de protecciones de capa 2, que permitió envenenar ARP y leer credenciales de una aplicación que viajaba en HTTP; y (3) cinco vulnerabilidades en la aplicación web, entre ellas una inyección SQL que expuso las contraseñas de todos los usuarios.')
para('Se registraron 9 hallazgos: 4 altos y 5 medios, ninguno crítico, ordenados por severidad. Las cinco vulnerabilidades web fueron corregidas y verificadas en el mismo repositorio, con un commit por corrección; las de red quedaron mitigadas con WPA3-SAE, PMF, aislamiento de clientes y una contraseña de alta entropía, cuya eficacia se comprobó repitiendo los ataques.')

# ---------------- 2. Alcance ----------------
h('2. Alcance y metodología')
para('Todos los activos evaluados son propios: tres máquinas virtuales (atacante, gateway y víctima) sobre una red interna aislada de VirtualBox, un punto de acceso levantado con hostapd sobre radios virtuales mac80211_hwsim, y un sitio y una aplicación desplegados en el gateway. Quedaron fuera de alcance las redes de terceros, la red doméstica de producción y cualquier host de internet.')
para('Metodología: PTES para las fases y OWASP Testing Guide para la aplicación. El ataque inalámbrico se ejecutó sobre un AP propio y un cliente propio; el deauth se dirigió únicamente al BSSID del laboratorio. La captura con adaptador externo se limitó a la red propia y no se conservaron capturas de otras redes.')
para('Herramientas: aircrack-ng (airmon, airodump, aireplay, aircrack), hcxdumptool/hcxtools, hashcat, hostapd, wpa_supplicant, iw, arpspoof, tcpdump/tshark, openssl, curl, Apache, MariaDB, PHP 8.4 y git.')
para('Limitaciones declaradas: las radios son virtuales, por lo que la comparación WEP se documenta como limitación del entorno (la reinyección no generó diversidad de IVs suficiente para el ataque PTW); no se usó hardware inalámbrico real.')

# ---------------- 3. Hallazgos ----------------
h('3. Hallazgos')
table(['ID','Hallazgo','OWASP','CWE','CVSS 3.1','Sev.','Estado'],
[['H-05','Inyección SQL en búsqueda de usuarios','A03','CWE-89','8.8','Alta','Corregido'],
 ['H-07','Inyección de comandos en ping','A03','CWE-78','8.8','Alta','Corregido'],
 ['H-02','ARP spoofing y DNS spoofing sin protección','A01','CWE-300','8.1','Alta','Mitigado'],
 ['H-03','Credenciales transmitidas por HTTP','A02','CWE-319','7.5','Alta','Corregido'],
 ['H-01','Clave WPA2-PSK débil recuperable offline','A02','CWE-521','6.5','Media','Corregido'],
 ['H-08','Falta de control de autorización (IDOR)','A01','CWE-639','6.5','Media','Corregido'],
 ['H-06','XSS reflejado y almacenado','A03','CWE-79','6.1','Media','Corregido'],
 ['H-04','AP en modo transición WPA3/WPA2 (downgrade)','A02','CWE-757','5.9','Media','Corregido'],
 ['H-09','Contraseñas almacenadas con MD5 sin salt','A02','CWE-916','5.9','Media','Pendiente']],
 widths=[1.2,5.3,1.6,1.9,1.5,1.3,1.9])

para('La tabla está ordenada por severidad (CVSS descendente). El detalle se agrupa por dominio técnico —red, tránsito y aplicación— para facilitar la lectura del informe.')
para('')
para('H-01 · Clave WPA2-PSK débil', bold=True)
para('El handshake de 4 vías del AP de laboratorio se capturó con airodump-ng tras un deauth controlado. Con un diccionario de 200.000 candidatas, la clave "lab12345" se recuperó en 7 segundos: 12.573 k/s con aircrack y 12.482 H/s con hashcat modo 22000 sobre CPU. Impacto: un tercero dentro del alcance de radio entra a la red y, con ello, a todo lo que no tenga cifrado propio. Evidencia: E1-01 a E1-07.')
fig('../evidencias/ej1/E1-06-aircrack-key-found.png',
    'Figura 1. Recuperación de la clave WPA2 del laboratorio con aircrack-ng (E1-06).')
para('H-02 · ARP spoofing, DNS spoofing y MITM', bold=True)
para('Se envenenaron las tablas ARP de la víctima y del gateway con arpspoof en ambos sentidos, verificando que la víctima resolvía 10.10.10.1 hacia la MAC del atacante. Con el reenvío de paquetes activo, el ataque es transparente para el usuario. Además se ejecutó DNS spoofing: con la consulta interceptada, la víctima resolvió intranet.lab a la IP del atacante y recibió un sitio falso, mientras la barra de direcciones seguía mostrando el dominio legítimo; al detener el ataque, la resolución volvió sola al gateway. Impacto: interceptación, suplantación de servicios y captura de credenciales. Evidencia: E2-01, E2-02, E2-09a y E2-09b.')
para('H-03 · Credenciales en claro por HTTP', bold=True)
para('Un POST de login sobre HTTP expuso "username=vboxuser&password=ClaveDePrueba123" en el archivo de captura. El mismo POST sobre HTTPS solo mostró registros TLS de tipo handshake y Application Data, sin contenido legible; el cliente rechazó el certificado autofirmado y el servidor envió HSTS con max-age=300. Evidencia: E2-03 a E2-06 y E2-08.')
fig('../evidencias/ej2/E2-03-http-credenciales.png',
    'Figura 2. Credenciales capturadas en claro sobre HTTP (tshark y xxd, E2-03).')
para('H-04 · Modo transición como puerta trasera', bold=True)
para('Con el AP en WPA3-SAE, el intento de diccionario no produjo material crackeable (hcxpcapngtool: no hashes written), lo que confirma la propiedad de SAE. Sin embargo, al habilitar el modo transición, un cliente WPA2 se asoció y su handshake se crackeó con la misma lista. Impacto: activar WPA3 pero aceptar WPA2 anula la protección. Evidencia: E1-09b, E1-10a y E1-10b.')
para('H-05 a H-08 · Aplicación web', bold=True)
para('En DVWA se explotaron cinco vulnerabilidades: inyección SQL con UNION que expuso usuarios y hashes MD5; XSS reflejado y almacenado con ejecución de script en el navegador; inyección de comandos que ejecutó "id" como www-data; y un bypass de autorización donde un usuario sin rol de administrador obtuvo los datos de todos los usuarios. Evidencia: E3-01.')
fig('../evidencias/ej3/E3-01-poc-5-vulnerabilidades.png',
    'Figura 3. Los cinco PoC contra el estado vulnerable de la aplicación (E3-01).')
para('H-09 · MD5 para contraseñas', bold=True)
para('La tabla users almacena hashes MD5 sin salt, verificables con tablas públicas. Queda pendiente de corrección por requerir migración de credenciales.')


para('')
para('Comparación de protocolos: WEP, WPA2 y WPA3', bold=True)
para('La misma red se configuró en WEP y en WPA3-SAE, además del WPA2 ya descrito. En WEP el AP levantó correctamente (AP-ENABLED, clave de 104 bits), pero la reinyección de ARP con radios virtuales no produjo diversidad de IVs suficiente (60 de 5.000), por lo que el ataque PTW no se completó; se documenta como limitación del entorno. Técnicamente WEP es trivialmente vulnerable porque RC4 con un IV de 24 bits reutiliza el keystream: al repetirse el IV, dos mensajes comparten la misma secuencia y el XOR de ambos elimina el cifrado. WPA2 corrige eso con el 4-way handshake y CCMP, pero conserva una debilidad estructural explotada por KRACK: la reinstalación de claves permite reutilizar nonces y descifrar tráfico. WPA3 lo mitiga con SAE, un intercambio autenticado por contraseña que deriva una clave distinta por intento (sin ataque offline) y con PMF obligatorio, que protege las tramas de gestión y por tanto el deauth.')

# ---------------- 4. Criptografía ----------------
h('4. Criptografía aplicada')
para('Del handshake TLS observado se identificaron los cuatro componentes que el enunciado pide distinguir: intercambio de claves con ECDHE sobre Curve25519 (X25519), cifrado simétrico AES-256-GCM, derivación de claves con HKDF-SHA384 y firma del certificado con RSA-PSS y SHA-256, dentro de la suite TLS_AES_256_GCM_SHA384 (evidencia E2-08).')
para('La distinción importa porque cada primitiva resuelve un problema distinto. Una función hash (SHA-256/384) no cifra: produce una huella de tamaño fijo, de una sola vía, y se usa para integridad y para derivar claves. El cifrado simétrico (AES-GCM) protege la confidencialidad del contenido con una clave compartida y, al ser AEAD, además autentica: cualquier bit alterado invalida la sesión. El cifrado asimétrico (RSA, ECDHE) resuelve el problema de compartir una clave por un canal inseguro y permite firmar, pero es demasiado lento para cifrar el tráfico completo. Por eso TLS combina los tres: asimétrico para acordar la clave, simétrico para los datos y hash para integridad y derivación.')
para('MD5 y SHA-1 ya no son aceptables en este contexto por colisiones prácticas: desde SHAttered (2017) es posible generar dos documentos distintos con el mismo hash SHA-1, y MD5 permite colisiones elegidas en segundos. En TLS eso significaría poder falsificar una firma o un certificado, por lo que ambos están excluidos de las suites modernas y los navegadores los rechazan.')
para('El forward secrecy que aporta ECDHE es lo que hace que la interceptación del Ej.2 sea inútil a futuro: las claves de sesión son efímeras y no se derivan de la clave privada del servidor. Aun capturando el tráfico y obteniendo después esa clave privada, el contenido sigue siendo ilegible. Ese es el argumento técnico de por qué el .pcap de HTTPS no se puede descifrar, mientras el de HTTP sí.')
para('HSTS complementa lo anterior contra el downgrade: una vez que el navegador recibe Strict-Transport-Security, no intenta HTTP para ese dominio durante max-age. Su límite es el primer acceso, antes de haber visto el header, y por eso se recomienda preload.')

# ---------------- 4. ATT&CK ----------------
h('5. Mapeo MITRE ATT&CK')
table(['Técnica','ID','Dónde se usó','Hallazgo'],
[['Brute Force: Password Cracking','T1110.002','Diccionario sobre handshake WPA2','H-01'],
 ['Adversary-in-the-Middle: ARP Cache Poisoning','T1557.002','arpspoof entre víctima y gateway','H-02'],
 ['Network Sniffing','T1040','Captura de credenciales HTTP','H-03'],
 ['Exploit Public-Facing Application','T1190','SQLi, XSS y command injection en DVWA','H-05, H-06, H-07'],
 ['Command and Scripting Interpreter','T1059','Ejecución de "id" vía inyección de comandos','H-07'],
 ['Valid Accounts','T1078','Acceso con la clave Wi-Fi recuperada','H-01'],
 ['Exploitation for Privilege Escalation','T1068','Bypass de autorización en API de usuarios','H-08']],
 widths=[6.0,2.2,5.2,2.0])

# ---------------- 5. Recomendaciones ----------------
h('6. Recomendaciones')
table(['Prioridad','Acción','Estado','Esfuerzo'],
[['1','Migrar a WPA3-SAE con PMF obligatorio y desactivar el modo transición','Implementado','Bajo'],
 ['2','Contraseña de alta entropía (13+ caracteres mixtos) y rotación','Implementado','Bajo'],
 ['3','Aislamiento de clientes (ap_isolate) y segmentación de IoT por VLAN','Implementado / planificado','Medio'],
 ['4','Desactivar WPS y administración remota del AP','Implementado','Bajo'],
 ['5','Publicar la aplicación solo por HTTPS con HSTS y TLS 1.2+','Implementado','Bajo'],
 ['6','Consultas parametrizadas y escape de salida en toda la aplicación','Implementado','Bajo'],
 ['7','Control de autorización en el servidor para cada recurso','Implementado','Medio'],
 ['8','Migrar contraseñas a Argon2id con rehash al iniciar sesión','Pendiente','Medio'],
 ['9','802.1X/EAP-TLS con RADIUS y detección de ARP spoofing (DAI)','Recomendado','Alto']],
 widths=[1.8,9.5,3.2,2.0])

para('')
para('Sobre el orden: las acciones 1 a 4 cierran el vector de entrada inalámbrico; la 5 elimina la exposición de credenciales en tránsito; las 6 y 7 eliminan las causas raíz del código, no solo los payloads probados. La 8 y la 9 quedan como trabajo planificado y así se declaran.')

# ---------------- 6. Conclusiones ----------------
h('7. Conclusiones')
para('El ejercicio muestra que la mayor parte del riesgo no vino de fallos exóticos sino de decisiones por defecto: una contraseña corta, un protocolo antiguo, tráfico sin cifrar y código que concatena datos en consultas. Cada uno de esos problemas se corrigió con una medida concreta y se verificó repitiendo el mismo ataque, que es la única forma de demostrar que la remediación funciona.')
para('La comparación entre protocolos aportó el matiz más útil: WPA3-SAE resistió el ataque offline, pero el modo transición devolvió la debilidad de WPA2. Configurar el protocolo correcto sin retirar el antiguo no es hardening, es una ilusión de hardening.')

# ---------------- Anexos ----------------
h('8. Anexos')
para('Repositorio: github.com/maruzs/proyecto2-seginf — 32 commits; el estado vulnerable está etiquetado en el commit e531814 y cada corrección tiene su propio commit.')
para('Evidencia: evidencias/ej1 (13 capturas), evidencias/ej2 (7 capturas y 2 archivos pcap), evidencias/ej3 (PoC y verificación). Índice completo en evidencias/registro_evidencia.md.')
para('Bitácora de decisiones e incidencias: docs/BITACORA.md. Referencia de comandos y conceptos: docs/COMANDOS.md y docs/CONCEPTOS.md.')

doc.save('informe.docx')
print("informe.docx generado")
