<!-- .slide: class="section" -->

<header>
	<h1>XSLT</h1>
	<p>Transformace a vizualizace XML dat</p>
</header>

---

# Princip transformace

<!-- .slide: class="normal centered" -->

![XSLT princip](assets/xslt.svg)

---

# XSLT v informačním systému

- **XSLT** – styl je sada **šablon** přiřazených uzlům vstupu výrazy XPath
- Typické výstupy
	- HTML – čitelné zobrazení dokladu (faktura, datová zpráva)
	- SVG – grafy, schémata; _XSL-FO_ → PDF – tiskové sestavy
	- jiné XML – převod formátů při integraci (ISDOC ↔ UBL)
- Vydavatelé formátů často dodávají hotové styly (např. _XRechnung_)
- Transformace běží na serveru: _libxslt_ (PHP `XSLTProcessor`, `xsltproc`), _Saxon_ (XSLT 3.0)
	- prohlížeče podporu ruší (Chrome od verze 158, 11/2026)

---

# Příklad: zobrazení faktury ISDOC

```xslt [1-2|3-12|8,14-20]
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:i="http://isdoc.cz/namespace/2013" exclude-result-prefixes="i">
  <xsl:template match="/i:Invoice">
    <html><body>
      <h1>Faktura <xsl:value-of select="i:ID"/></h1>
      <table>
        <tr><th>Položka</th><th>Množství</th><th>Cena bez DPH</th></tr>
        <xsl:apply-templates select="i:InvoiceLines/i:InvoiceLine"/>
      </table>
      <p>K úhradě: <xsl:value-of select="i:LegalMonetaryTotal/i:PayableAmount"/> Kč</p>
    </body></html>
  </xsl:template>

  <xsl:template match="i:InvoiceLine">
    <tr>
      <td><xsl:value-of select="i:Item/i:Description"/></td>
      <td><xsl:value-of select="concat(i:InvoicedQuantity, ' ', i:InvoicedQuantity/@unitCode)"/></td>
      <td><xsl:value-of select="i:LineExtensionAmount"/></td>
    </tr>
  </xsl:template>
</xsl:stylesheet>
```
<!-- .element: style="font-size: 0.8em" -->

---

# Příklad: použití a výsledek

- `xsl:…` – instrukce XSLT, ostatní elementy se kopírují na výstup
	- `apply-templates` – zpracuj vybrané uzly šablonami, `value-of` – vlož hodnotu
- `xsltproc faktura-html.xsl faktura.isdoc > faktura.html`

<div style="border: 1px solid #888; padding: 0.2em 1em; font-size: 0.65em; width: 60%; margin: 0.5em auto;">
<h3 style="margin: 0.2em 0;">Faktura FV-2026-0142</h3>
<table>
<tr><th>Položka</th><th>Množství</th><th>Cena bez DPH</th></tr>
<tr><td>Vývoj modulu fakturace</td><td>10 h</td><td>12000</td></tr>
<tr><td>Licence – roční podpora</td><td>1 ks</td><td>3000</td></tr>
</table>
<p style="margin: 0.2em 0;">K úhradě: 18150 Kč</p>
</div>

- Soubory: [faktura.isdoc](assets/faktura.isdoc), [faktura-html.xsl](assets/faktura-html.xsl)
