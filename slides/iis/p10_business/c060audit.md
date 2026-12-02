<!-- .slide: class="section" -->

<header>
  <h1>Historie a audit změn</h1>
</header>

---

# Proč uchovávat historii změn
- Dohledatelnost – **kdo, co a kdy** změnil
	- řešení sporů a reklamací („objednávku jsem nerušil“), hledání chyb
	- bezpečnost – odhalení zneužitého účtu
- Legislativa a předpisy – účetnictví, zdravotnictví, veřejná správa
- Pozor na GDPR: historie obsahuje osobní údaje → omezit rozsah a dobu uchování, pamatovat na právo na výmaz
- **Audit log** (business události pro uživatele a správce) není aplikační log (technické události pro vývojáře)

---

# Přístupy k uchování historie
- **Auditní tabulka** – uživatel, čas, entita, akce, původní a nová hodnota
	- zapisovat ve stejné transakci jako samotnou změnu
	- Laravel: _model events_, balíčky `laravel-auditing`, `laravel-activitylog`
	- pozor: hromadné `update()` přes _query builder_ události modelu nevyvolá
- _Soft delete_ – místo smazání se nastaví `deleted_at` (Laravel `SoftDeletes`)
	- pozor na unikátní omezení a dotazy, které „smazané“ záznamy nevyřadí
- Temporální tabulky – historii řádků uchovává SŘBD (SQL:2011; MariaDB, SQL Server)
	- `SELECT * FROM orders FOR SYSTEM_TIME AS OF '2026-01-01'`
- _Event sourcing_ – ukládá se posloupnost událostí, stav se z nich odvozuje; mocné, ale složité
