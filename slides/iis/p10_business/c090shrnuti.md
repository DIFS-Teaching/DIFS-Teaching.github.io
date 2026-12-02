# Shrnutí
- Business vrstva implementuje případy užití nezávisle na uživatelském rozhraní; vstupním bodem je vrstva služeb
- Jeden případ užití odpovídá jedné krátké DB transakci, externí volání až po jejím potvrzení
- Integritní omezení v databázi jsou poslední pojistka, zejména `UNIQUE` proti souběhu
- Souběh je nutné řešit vědomě: pesimistické nebo optimistické zamykání
- Business transakce přes více požadavků: stavy, rezervace s expirací, idempotence; napříč systémy ságy s kompenzacemi (PIS)
- Důležité změny auditovat ve stejné transakci

---

# Literatura a odkazy
- M. Fowler: _Patterns of Enterprise Application Architecture_. Addison-Wesley, 2002
- M. Kleppmann: _Designing Data-Intensive Applications_. O'Reilly, 2017 – kapitola 7 (Transactions)
- Laravel: [Database Transactions](https://laravel.com/docs/database#database-transactions)
- C. Richardson: [Pattern: Saga](https://microservices.io/patterns/data/saga.html), [Pattern: Transactional outbox](https://microservices.io/patterns/data/transactional-outbox.html)
