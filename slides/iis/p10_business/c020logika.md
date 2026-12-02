<!-- .slide: class="section" -->

<header>
  <h1>Organizace business logiky</h1>
</header>

---

# Transaction Script
- **Transaction Script** – každý případ užití je jedna procedura (metoda), která provede vše potřebné
	- načte data, ověří pravidla, provede změny, uloží
- Jednoduché a přímočaré, vhodné pro menší IS s jednoduchou logikou
- Se složitostí roste duplicita – společná pravidla se kopírují mezi skripty
- Názvy vzorů v této části podle M. Fowler: _Patterns of Enterprise Application Architecture_ (2002)

---

# Doménový model
- **Doménový model** – business pravidla jsou součástí objektů (entit), které modelují doménu
	- Objednávka sama hlídá, kdy ji lze měnit a kolik vstupenek smí mít
- _Anemický model_ – entity jsou jen přepravky na data, veškerá logika je ve službách (≈ _transaction script_)
- _Bohatý model_ – entity zapouzdřují data i chování
	- Vyplatí se u složitější domény s mnoha pravidly
- V Laravelu: metody Eloquent modelů
	- Pozor, aby se model nestal „vším v jednom“ (_god object_)

---

# Doménový model – příklad

```php
// app/Models/Order.php
class Order extends Model
{
    // ... vztah tickets(): hasMany(Ticket::class)

    public function addTicket(Show $show, int $seatId): Ticket
    {
        if ($this->status !== 'reserved') {
            throw new BusinessException('Objednávku již nelze měnit');
        }
        if ($this->tickets()->count() >= 10) {
            throw new BusinessException('Nejvýše 10 vstupenek na objednávku');
        }
        return $this->tickets()->create(
            ['show_id' => $show->id, 'seat_id' => $seatId]);
    }
}
```
<!-- .element style="height: 15.5em; width: 36em" -->

Note:
Pravidla hlídá entita sama, ne volající kód. Kontrola stavu – objednávku lze měnit jen ve stavu reserved, bez ohledu na to, zda volá web, API nebo CLI (zárodek stavového automatu, viz Stavy objednávky). Limit 10 vstupenek je na jediném místě. Porušení pravidla = výjimka, kterou volající vrstva převede na odpověď. Vstupenka vzniká jen přes objednávku (`$this->tickets()`), ne `Ticket::create()` – ukázka agregátu. V anemickém modelu by tytéž podmínky byly ve službě.
Pozor: `count() >= 10` není bezpečné při souběhu (write skew, viz Anomálie souběhu); obsazené místo řeší až `UNIQUE`.

---

# Service Layer
- **Service layer** – vrstva služeb tvořící rozhraní business vrstvy
	- jedna metoda ≈ jeden případ užití
	- volají ji controllery, API, příkazy CLI, plánované úlohy
- Koordinuje doménové objekty a externí služby
- Definuje **hranice transakcí**
- Zůstává tenká – řídí, _co_ se má stát; jednotlivá pravidla mohou být v doménovém modelu

---

# Služba – příklad (Laravel)

```php
// app/Services/ReservationService.php
public function reserve(User $user, Show $show, array $seats): Order
{
    return DB::transaction(function () use ($user, $show, $seats) {
        $order = Order::open($user, $show);  // stav reserved
        foreach ($seats as $seatId) {
            $order->addTicket($show, $seatId);
        }
        return $order;
    });
}
```

- Vytvoření objednávky i všech vstupenek proběhne v jedné transakci
- Selže-li kterékoli místo, celá rezervace se zruší

---

# Použití služby v controlleru

```php
public function store(ReserveRequest $request, Show $show,
                      ReservationService $reservations)
{
    try {
        $order = $reservations->reserve(
            $request->user(), $show, $request->input('seats'));
    } catch (BusinessException $e) {
        return back()->withErrors(['seats' => $e->getMessage()]);
    }
    return redirect()->route('orders.show', $order);
}
```

- Controller: kontrola formátu vstupu (`ReserveRequest`), volání služby, výběr odpovědi
- Služba se do controlleru předá pomocí _dependency injection_

---

# Přístup k datům: Active Record × Data Mapper
- **Active Record** – objekt entity zná svou tabulku a sám se ukládá (`$order->save()`)
	- Laravel Eloquent, Ruby on Rails, Django ORM
	- Jednoduché, ale doménový model je pevně svázán s databází
- **Data Mapper** – entity jsou obyčejné objekty, ukládání zajišťuje samostatná vrstva
	- Doctrine ORM (Symfony), Hibernate (Java)
	- Často spolu s _repozitáři_: `OrderRepository::findExpired()`
- Pro většinu menších IS stačí Active Record, složitější dotazy lze soustředit do _query scopes_ nebo repozitářů

---

# Agregát
- Pojem z _Domain-Driven Design_ (E. Evans, 2003)
- **Agregát** – skupina objektů, které se mění společně a navenek vystupují jako celek
	- Objednávka a její vstupenky; ke vstupenkám se přistupuje přes objednávku
	- Jeden kořenový objekt (_aggregate root_) – `Order`
- Pravidla uvnitř agregátu musí platit vždy → změna agregátu = **jedna transakce**
- Mezi agregáty (objednávka × představení × platba) stačí volnější vazba
	- odkaz pomocí ID, konzistence se může dorovnat později (viz transakce napříč službami)
