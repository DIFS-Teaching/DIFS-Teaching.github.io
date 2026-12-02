<!-- .slide: class="section" -->

<header>
  <h1>Business pravidla a integrita</h1>
</header>

---

# Kde kontrolovat pravidla

| Kontrola | Kde | Účel |
|---|---|---|
| Formát vstupu | klient (HTML, JavaScript) | komfort uživatele, lze obejít |
| Formát vstupu | controller (_Form Request_) | odmítnutí neplatných požadavků |
| Business pravidla | business vrstva | závazné rozhodnutí |
| Integritní omezení | databáze | poslední pojistka, souběh |

- Kontrola na klientu **nikdy nenahrazuje** kontrolu na serveru
- Stejné pravidlo může být kontrolováno na více místech, závazná je business vrstva a databáze

---

# Integritní omezení jako pojistka
- **Integritní omezení** – pravidla, jejichž dodržení zaručuje SŘBD bez ohledu na aplikaci
	- `NOT NULL`, `CHECK (price >= 0)`, `UNIQUE`, primární klíč
	- cizí klíč (_referenční integrita_) a chování při mazání rodičovského záznamu: `ON DELETE RESTRICT`, `CASCADE`, `SET NULL`
- Chrání data i před chybami v aplikaci, ručními zásahy, importy nebo jinou aplikací nad stejnou databází
- Ne vše lze rozumně vyjádřit v databázi
	- „vstupenky lze vrátit nejpozději 2 hodiny před začátkem“ → business vrstva
- Podrobněji viz IDS a přednáška o databázové vrstvě

---

# Check-then-act: souběh v praxi

```php
// Chybně: mezi kontrolou a vložením může jiný požadavek místo obsadit
$taken = Ticket::where('show_id', $show->id)
               ->where('seat_id', $seatId)
               ->exists();
if (!$taken) {
    $order->tickets()->create(
        ['show_id' => $show->id, 'seat_id' => $seatId]);
}
```

- Dva souběžné požadavky: oba zjistí, že je místo volné, oba vloží vstupenku → **dvojí prodej**
- Samotná transakce nepomůže – při výchozí úrovni izolace oba vidí stav „volno“

---

# Řešení: integritní omezení

```php
$table->unique(['show_id', 'seat_id']);       // migrace

// Order::addTicket()
try {
    return $this->tickets()->create(
        ['show_id' => $show->id, 'seat_id' => $seatId]);
} catch (UniqueConstraintViolationException $e) {
    throw new BusinessException("Místo $seatId je již obsazené");
}
```

- Databáze rozhodne atomicky – druhý `INSERT` selže a výjimka zruší celou rezervaci
- Kontrolu předem (`exists()`) lze ponechat kvůli srozumitelné odpovědi, závazná je ale databáze
