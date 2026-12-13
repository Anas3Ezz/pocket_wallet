# Pocket Wallet: Domain Model (Sprint 1)

The core types the app is built on. Home (Sprint 1) uses them with fake data.

```mermaid
classDiagram
  class Account {
    String id
    String holderName
    String phone
    Money balance
  }
  class Transaction {
    String id
    TransactionType type
    Money amount
    String counterparty
    DateTime createdAt
  }
  class Money {
    Decimal amount
    String currency
  }
  class TransactionType {
    <<enumeration>>
    moneyIn
    moneyOut
  }
  Account --> Money : balance
  Transaction --> Money : amount
  Transaction --> TransactionType : type
```

## Types

### Money
Immutable value object (Kata 1, `lib/core/money.dart`).
- `amount`: `Decimal`. Never `double`.
- `currency`: `String` (`"EGP"` for now).
- Rules: add, subtract and compare only within the same currency; mixing currencies throws.

### TransactionType
`enum TransactionType { moneyIn, moneyOut }`

### Transaction
Freezed class (immutable, value equality, `copyWith`).
- `id`: `String`
- `type`: `TransactionType`
- `amount`: `Money`, always positive
- `counterparty`: `String`, the person or business on the other side
- `createdAt`: `DateTime`

### Account
Freezed class.
- `id`: `String`
- `holderName`: `String`
- `phone`: `String`
- `balance`: `Money`

## Decisions

1. **Amount is always positive; `type` gives the direction.**
   One source of truth. A signed amount plus a type could contradict each other (type `moneyIn`, amount `-200`).
   The +/- sign is added only when displaying.

2. **`TransactionType` is an enum, not a sealed class.**
   Money in and money out carry the same data, so a sealed class adds nothing.
   It becomes a sealed class when variants need different fields (e.g. a status where `Failed` carries a `reason`).

3. **`Account.balance` is stored, not computed in the app.**
   Home loads only the 5 latest transactions, so summing them would give a wrong balance.
   The server owns the balance and updates it on every transaction (minus money out, plus money in).

4. **No JSON serialization yet.**
   Sprint 1 uses fake data. `fromJson`/`toJson` come with the API in Sprint 3.
