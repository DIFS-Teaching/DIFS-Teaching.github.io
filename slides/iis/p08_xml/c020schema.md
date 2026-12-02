<!-- .slide: class="section" -->

<header>
    <h1>Schémata</h1>
    <p>Formální popis formátu dokumentu</p>
</header>

---

# Co popisuje schéma

- **Schéma** definuje, jak vypadá platný dokument daného formátu = **metadata**
	- jména elementů a atributů, jmenný prostor
	- struktura: vnoření, pořadí, povinnost a počet výskytů (kolekce)
	- datové typy: datum, částka, výčet hodnot (např. `DocumentType` 1–7: faktura, dobropis, zálohová faktura, …)
- K čemu je v IS
	- **validace** přijatých dokumentů před dalším zpracováním
	- „smlouva“ mezi systémy a dokumentace formátu
	- generování tříd a kódu pro čtení a zápis
- Obdoba _JSON Schema_ a _OpenAPI_ pro JSON (p06, p07)

---

# Jazyky schémat

- **DTD** (_Document Type Definition_) – historický, vlastní syntaxe (ne XML), málo datových typů
- **XSD** (_XML Schema Definition_) – zapsán v XML, datové typy, jmenné prostory
	- standard v praxi: ISDOC, UBL, podání finanční správě, ISO 20022
	- např. `xmllint --noout --schema isdoc-invoice-6.0.2.xsd faktura.isdoc`
- _RELAX NG_ – jednodušší alternativa XSD (např. ODF)
- **Schematron** – business pravidla, která XSD nepostihne
	- podmínky zapsané výrazy _XPath_
	- ISDOC: „dobropis musí obsahovat odkaz na původní doklad“
- Typicky: nejprve validace XSD (struktura), potom Schematron (pravidla)
