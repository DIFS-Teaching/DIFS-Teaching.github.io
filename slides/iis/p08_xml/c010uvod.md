# Kde dnes potkáme XML

- Webová API a klientské aplikace dnes používají hlavně JSON (viz serializace, API)
- XML zůstává standardem pro **výměnu dokladů mezi organizacemi**
	- přesně definovaná schémata, dlouhodobá stabilita, podpora elektronického podpisu
- **E-government** – _datové schránky_ (SOAP rozhraní, podepsané zprávy), podání finanční správě (přiznání k DPH, kontrolní hlášení), ČSSZ, eRecept
- **Bankovnictví** – ISO 20022: platební příkazy (`pain.001`), výpisy z účtu (`camt.053`), SEPA a SWIFT
- **Identita** – _SAML 2.0_ (jednotné přihlášení, např. eduID.cz), podpisy _XAdES_
- **Dokumenty a modely** – DOCX, XLSX, ODT, SVG, procesní modely _BPMN 2.0_

---

# Elektronická fakturace

- **ISDOC** – český formát elektronické faktury (MV ČR, verze 6.0.2)
	- podporují ho běžné české účetní systémy
- **EN 16931** – evropská norma pro e-faktury, povoluje dvě XML syntaxe: _UBL 2.1_ a _UN/CEFACT CII_
	- veřejní zadavatelé v EU musí takové faktury přijímat (směrnice 2014/55/EU)
	- síť _Peppol_ pro výměnu dokladů (UBL)
- Povinná e-fakturace v okolních státech
	- Německo – _XRechnung_, _ZUGFeRD_ (PDF s vloženým XML), Polsko – _KSeF_
- _ViDA_ (_VAT in the Digital Age_) – od 2030 povinná e-fakturace přeshraničních B2B plnění v EU

---

# Příklad: faktura ISDOC

```xml
<Invoice xmlns="http://isdoc.cz/namespace/2013" version="6.0.2">
  <DocumentType>1</DocumentType>
  <ID>FV-2026-0142</ID>
  <IssueDate>2026-11-30</IssueDate>
  <AccountingSupplierParty>
    <Party>
      <PartyIdentification><ID>12345678</ID></PartyIdentification>
      <PartyName><Name>Dodavatel s.r.o.</Name></PartyName>
      …
  <InvoiceLines>
    <InvoiceLine>
      <InvoicedQuantity unitCode="h">10</InvoicedQuantity>
      <LineExtensionAmount>12000</LineExtensionAmount>
      <Item><Description>Vývoj modulu fakturace</Description></Item>
      …
  <LegalMonetaryTotal>
    <PayableAmount>18150</PayableAmount>
  </LegalMonetaryTotal>
</Invoice>
```
<!-- .element: style="font-size: 0.6em" -->

- Úplný příklad: [faktura.isdoc](assets/faktura.isdoc)

---

# Elementy nebo atributy?

- Data lze zapsat jako obsah elementu i jako hodnotu atributu

```xml
<InvoicedQuantity unitCode="h">10</InvoicedQuantity>
```

```xml
<InvoicedQuantity>
  <Value>10</Value>
  <UnitCode>h</UnitCode>
</InvoicedQuantity>
```

- **Atributy** – jednoduché hodnoty bez vnitřní struktury, typicky _metadata_ (jednotka, měna, verze, jazyk)
	- nelze je opakovat ani dále strukturovat
- **Elementy** – vlastní data, struktury a kolekce
- Volbu určuje autor formátu, zpracovávající aplikace se musí řídit schématem

---

# Mixed content

- Element může obsahovat směs vnořených elementů a textu

```xml [3-4]
<person>
   <firstName>John</firstName>
   <description>Mr. Smith is <strong>very important</strong> and
		should be given <em>special care</em>.</description>
</person>
```

- Pořadí elementů je významné (srov. s JSON)
- Typické pro dokumentové formáty (XHTML, DOCX, ODT), v datových formátech (ISDOC) se nepoužívá

---

# Jmenné prostory

- Dokument často kombinuje více formátů: faktura + podpis, SOAP obálka + zpráva, XSLT + HTML
- **Jmenný prostor** (_namespace_) – identifikace formátu pomocí URI
	- URI je jen jednoznačný identifikátor, nemusí na něm nic být

```xml
<Invoice xmlns="http://isdoc.cz/namespace/2013" version="6.0.2">
  <ID>FV-2026-0142</ID>
  …
  <ds:Signature xmlns:ds="http://www.w3.org/2000/09/xmldsig#">…</ds:Signature>
</Invoice>
```
<!-- .element: style="font-size: 1em" -->

- `xmlns="…"` – výchozí jmenný prostor, `xmlns:ds="…"` – prefix `ds`
- Prefix je jen zkratka, podstatná je dvojice **(URI, jméno)** – nutné i v XPath a XSLT
