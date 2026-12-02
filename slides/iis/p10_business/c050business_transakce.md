<!-- .slide: class="section" -->

<header>
  <h1>Business transakce</h1>
</header>

---

# Business transakce: nákup vstupenek
- Výběr představení → výběr míst → údaje → platba → vstupenky
	- několik HTTP požadavků, trvá minuty, uživatel může kdykoli odejít
	- zapojuje externí službu (platební brána)
- Databázovou transakci nelze držet otevřenou přes více požadavků (spojení, zámky, škálování)
- Atomičnost a izolaci je nutné zajistit **na aplikační úrovni**
	- Dříve vnořené či dlouhé transakce, dnes stavy, rezervace a kompenzace

---

# Rezervace s expirací
- Každý krok = samostatná krátká DB transakce, mezi kroky je stav uložen v databázi
- Izolace: místa jsou po dobu nákupu **dočasně blokována** (objednávka s `expires_at`)
	- Ostatní uživatelé vidí místa jako obsazená
	- Po vypršení plánovaná úloha (Laravel _Scheduler_) objednávku označí jako expirovanou a místa uvolní
- Atomičnost: objednávka skončí buď zaplacená, nebo zrušená či expirovaná a vše se vrátí
- Data editovaná přes více požadavků chrání optimistické zamykání (_optimistic offline lock_)

---

# Stavy objednávky
<!-- .slide: class="normal centered fullspace" -->

![Stavový diagram objednávky](assets/order-states.svg) <!-- .element: style="width:1750px;margin:0.3em auto;display:block" -->

- Přechody provádí jen business vrstva – např. `$order->markPaid()` ověří výchozí stav, nepovolený přechod je chyba

---

# Idempotence
- Stejný požadavek může přijít **vícekrát** – dvojklik, obnovení stránky, opakování po vypršení časového limitu, opakovaný _webhook_ platební brány
- **Idempotentní operace** – opakované provedení má stejný efekt jako jedno provedení
- Techniky
	- _Post/Redirect/Get_ – po zpracování `POST` přesměrovat
	- unikátní klíč operace uložený s `UNIQUE` – např. hlavička `Idempotency-Key` (návrh IETF)
	- přechod jen z očekávaného stavu – `markPaid()` na zaplacené objednávce nic nezmění

---

# Transakce napříč službami
- Business operace často zahrnuje více systémů – vlastní DB, platební brána, e-mail, sklad, jiné mikroslužby
- _Dvoufázové potvrzení_ (2PC) blokuje zdroje a externí služby jej nepodporují → v současných IS se spíše nepoužívá
- **Sága** – posloupnost lokálních transakcí, ke každému kroku existuje _kompenzační transakce_, která jeho efekt věcně zruší (např. vrácení platby)
	- mezistavy jsou viditelné → _eventual consistency_
- _Transactional outbox_ – zpráva pro jiné systémy se uloží do DB ve stejné transakci jako data a odešle se později
- Podrobněji v předmětu **PIS**
