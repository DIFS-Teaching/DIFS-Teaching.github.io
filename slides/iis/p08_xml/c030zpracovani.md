<!-- .slide: class="section" -->

<header>
    <h1>Zpracování XML v aplikaci</h1>
</header>

---

# Způsoby zpracování

- **DOM** (_Document Object Model_) – celý dokument v paměti jako strom objektů
	- stejné rozhraní jako pro HTML v prohlížeči
	- v PHP `DOMDocument`, v Javě `DocumentBuilder`
- **XPath** – výběr uzlů ve stromu pomocí cesty, obdoba CSS selektorů
	- `/i:Invoice/i:InvoiceLines/i:InvoiceLine`, `//i:PayableAmount`
- **Proudové čtení** – dokument se čte postupně bez načtení celého stromu
	- velké soubory: import výpisů, exporty registrů
	- v PHP [XMLReader](https://www.php.net/manual/en/class.xmlreader.php), v Javě SAX, StAX

---

# Příklad: čtení faktury v PHP

```php
$doc = new DOMDocument();
$doc->load('faktura.isdoc');

$xp = new DOMXPath($doc);
$xp->registerNamespace('i', 'http://isdoc.cz/namespace/2013');

foreach ($xp->query('//i:InvoiceLine/i:Item/i:Description') as $popis) {
    echo $popis->textContent, "\n";
}
$castka = $xp->evaluate('number(/i:Invoice/i:LegalMonetaryTotal/i:PayableAmount)');
echo "K úhradě: $castka\n";
```
<!-- .element: style="font-size: 0.8em" -->

- Jmenný prostor je nutné zaregistrovat, i když dokument prefix nepoužívá
	- XPath bez prefixu hledá elementy mimo jmenný prostor a nenajde nic
- Alternativa pro jednoduché dokumenty: [SimpleXML](https://www.php.net/manual/en/book.simplexml.php)
