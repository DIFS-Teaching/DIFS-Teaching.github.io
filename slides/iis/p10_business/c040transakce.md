<!-- .slide: class="section" -->

<header>
  <h1>Transakce v business vrstvě</h1>
</header>

---

# Transakce
- **Transakce** – skupina operací, které se provedou buď všechny, nebo žádná
	- viz `beginTransaction()`, `commit()`, `rollBack()` v přednášce o databázové vrstvě
- Dva základní účely:
	1. **zotavení z chyb** – při chybě či výpadku uprostřed operace nezůstanou data v polovičatém stavu
	2. **izolace** souběžných operací – souběžné požadavky si navzájem nepřepisují data a nečtou rozpracované změny
- Ve webovém IS běží souběžně desítky až tisíce požadavků – souběh je běžný stav, ne výjimka

---

# Vlastnosti ACID
- **Atomičnost** (_atomicity_) – provede se vše, nebo nic
- **Konzistence** (_consistency_) – transakce převede databázi z jednoho konzistentního stavu do jiného: platí integritní omezení i business pravidla
- **Izolovanost** (_isolation_) – souběžné transakce se navzájem neovlivňují; míru určuje _úroveň izolace_
- **Trvanlivost** (_durability_) – po potvrzení (`COMMIT`) změny přežijí i výpadek systému
- Atomičnost, izolovanost a trvanlivost zajišťuje SŘBD, za konzistenci odpovídá především aplikace (s pomocí integritních omezení)

---

# Databázová × business transakce
- **Databázová transakce** – zajišťuje SŘBD (vlastnosti ACID)
	- krátká, v rámci jednoho požadavku a jednoho databázového spojení
	- např. vytvoření objednávky se všemi vstupenkami
- **Business transakce** – ucelená operace z pohledu domény, která má také proběhnout celá nebo vůbec
	- trvá déle – více HTTP požadavků, čekání na uživatele či externí službu
	- např. nákup vstupenek: výběr míst → údaje → platba → vstupenky
- Business transakci nelze realizovat jednou DB transakcí → skládá se z více krátkých DB transakcí, atomičnost a izolaci musí zajistit **aplikace** (viz dále)

---

# Hranice transakce
- **Hranice transakce** – kde v kódu transakce začíná a končí (`COMMIT` / `ROLLBACK`), tj. které operace proběhnou jako celek
- Jeden **případ užití** = jedna transakce – typicky metoda služby
- Laravel: `DB::transaction()` – při výjimce provede `rollBack()`

```php
DB::transaction(function () use ($order) {
    $order->update(['status' => 'cancelled']);
    $order->tickets()->delete();          // uvolnění míst
});
```

- Jinde obdobně: Doctrine `wrapInTransaction()`, Django `transaction.atomic`, Spring `@Transactional`

---

# Co do databázové transakce nepatří
- **Volání externích služeb** – platební brána, e-mail, jiné API
	- Nelze je vrátit zpět – e-mail odeslaný z transakce, která pak selže
	- Jsou pomalé – transakce dlouho drží zámky a blokuje ostatní
- Čekání na uživatele – nejvýše jeden HTTP požadavek, delší operace → business transakce
- Externí akce až **po potvrzení** DB transakce
	- Laravel: `DB::afterCommit(…)`, úlohy ve frontě s `->afterCommit()`
- Časté chyby
	- zachycení výjimky bez opětovného vyhození → potvrzení polovičatých změn
	- práce bez transakce v režimu _autocommit_ – každý příkaz je samostatná transakce

---

# Ztracená aktualizace
<!-- .slide: class="normal centered fullspace" -->

![Ztracená aktualizace](assets/lost-update.svg) <!-- .element: style="height:800px;margin:0.3em auto;display:block" -->

---

# Anomálie souběhu
- **Ztracená aktualizace** (_lost update_) – dvě transakce přečtou a přepíší stejnou hodnotu, jedna změna se ztratí
- _Dirty read_ – čtení dosud nepotvrzených změn jiné transakce
- _Non-repeatable read_ – opakované čtení téhož řádku v rámci transakce vrátí jinou hodnotu
- _Phantom read_ – opakovaný dotaz vrátí jinou množinu řádků
- _Write skew_ – dvě transakce ověří podmínku nad stejnými daty, každá změní něco jiného a výsledek podmínku poruší
	- „nejvýše 10 vstupenek na zákazníka a představení“: dvě souběžné objednávky vidí 6 vstupenek, každá přidá 4 → 14

---

# Úrovně izolace (SQL standard)

| Úroveň | _Dirty read_ | _Non-repeatable read_ | _Phantom read_ |
|---|---|---|---|
| `READ UNCOMMITTED` | ano | ano | ano |
| `READ COMMITTED` | ne | ano | ano |
| `REPEATABLE READ` | ne | ne | ano |
| `SERIALIZABLE` | ne | ne | ne |

- Vyšší izolace = méně anomálií, ale více konfliktů; výchozí je `READ COMMITTED` (PostgreSQL, Oracle, SQL Server) nebo `REPEATABLE READ` (MySQL, MariaDB)
- **Ztracené aktualizaci ani _write skew_ výchozí úrovně nezabrání** → nutno řešit v aplikaci

---

# Pesimistické zamykání
- Přirozený první nápad: data, která chci měnit, **zamknu už při čtení**
	- `SELECT … FOR UPDATE` – ostatní transakce, které chtějí stejná data, čekají až do konce mé transakce
- Funguje spolehlivě, zamčením „rodičovského“ řádku (zákazník, objednávka) řeší i _write skew_
- Limity
	- **jen uvnitř jedné DB transakce** – nelze zamknout data na dobu, kdy je uživatel edituje ve formuláři
	- snižuje souběžnost – ostatní čekají, i když ke konfliktu nakonec nedojde
	- riziko _uváznutí_ (_deadlock_) – transakce čekají navzájem na své zámky

Note:
Podrobněji viz IDS. Laravel: `lockForUpdate()`. Uváznutí SŘBD detekuje a jednu transakci ukončí – lze ji opakovat (`DB::transaction(…, attempts: 3)`); prevence: zamykat vždy ve stejném pořadí, krátké transakce.

---

# Optimistické zamykání
- Předpoklad: konflikty jsou vzácné → **nezamykáme**, ale při zápisu ověříme, že data mezitím nikdo nezměnil
	- záznam nese číslo verze (nebo čas poslední změny), zápis uspěje jen při shodě verze a verzi zvýší
- Při konfliktu zápis selže → operaci zopakovat, nebo nechat rozhodnout uživatele („data mezitím změnil někdo jiný“)
- Řeší limity pesimistického zamykání
	- funguje i **přes více HTTP požadavků** – verze se načte s formulářem a ověří při uložení
	- nikdo nečeká, nehrozí uváznutí
- Nevýhoda: při častých konfliktech zbytečná práce a opakování

Note:
Jednoduché změny lze provést i atomickým příkazem s podmínkou – bez čtení a bez zámku: `UPDATE shows SET free_seats = free_seats - 2 WHERE id = 42 AND free_seats >= 2`; počet změněných řádků 0 znamená nedostatek míst. Optimistické zamykání: `UPDATE … SET …, version = version + 1 WHERE id = ? AND version = ?`.
