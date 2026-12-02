<!-- .slide: class="section" -->

<header>
  <h1>Role business vrstvy</h1>
</header>

---

# Business vrstva
- Prostřední vrstva třívrstvé architektury – též _aplikační_ či _doménová logika_, v MVC frameworcích součást _modelu_
- Implementuje **případy užití** systému
	- vytvoř rezervaci, zaplať objednávku, zruš rezervaci, vrať vstupenky, …
- Nezávislá na způsobu přístupu
	- Stejnou operaci může volat webové GUI, REST API, mobilní aplikace i plánovaná úloha
- Do jisté míry nezávislá na způsobu uložení dat
- Průběžný příklad: **rezervační systém kina** – představení, sedadla, objednávky, vstupenky, platby

---

# Co do business vrstvy patří
- Patří:
	- **business pravidla** – „rezervace vyprší po 15 minutách“
	- řízení případů užití – posloupnost kroků jedné operace
	- **hranice transakcí**
	- oprávnění ke konkrétním datům – „smí tento uživatel zrušit tuto objednávku?“
	- koordinace externích služeb – platební brána, e-mail
- Nepatří: zpracování HTTP požadavků a formulářů, generování HTML či JSON, sestavování SQL dotazů

---

# Časté chyby: logika na nesprávném místě
- _Fat controller_ – veškerá logika přímo v metodách controlleru
	- Pro jednoduché CRUD aplikace ještě funguje
	- S druhým kanálem (API, import, plánovaná úloha) vzniká **duplikace logiky** a každý kanál se chová trochu jinak
	- Obtížné testování – logiku nelze spustit bez HTTP požadavku
- Logika v šablonách – výpočty cen, filtrování podle oprávnění
- Logika v databázi – triggery, uložené procedury
	- Skrytá před vývojářem aplikace, obtížně se verzuje a testuje
	- Vhodné pro integritní omezení, ne pro business procesy
- Řešení: logiku soustředit do **business vrstvy** (služby, doménový model), ostatní vrstvy ji jen volají

---

# Vrstvy aplikace
<!-- .slide: class="normal centered fullspace" -->

![Vrstvy aplikace se servisní vrstvou](assets/vrstvy-service.svg) <!-- .element: style="height:820px;margin:0.3em auto;display:block" -->

Note:
CLI, plánovač = vstupy mimo HTTP: konzolové příkazy (`php artisan import:program`), plánované úlohy (Laravel Scheduler spouštěný cronem, např. rušení expirovaných rezervací) a workery front (odeslání e-mailu se vstupenkami). Volají stejné služby jako GUI a API, nemají vlastní logiku ani SQL.
