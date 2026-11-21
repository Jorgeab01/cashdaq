CREATE TABLE accounts (

    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    owner_id BIGINT NOT NULL,
    asset TEXT NOT NULL,
    kind TEXT NOT NULL,
    balance BIGINT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT accounts_kind_valid CHECK (kind IN ('AVAILABLE', 'HELD', 'SYSTEM')),
    CONSTRAINT accounts_asset_format CHECK (asset ~ '^[A-Z][A-Z0-9]*$'),
    CONSTRAINT accounts_non_negative_balance CHECK (kind = 'SYSTEM' OR balance >= 0),
    CONSTRAINT accounts_one_per_owner_asset_kind UNIQUE (owner_id, asset, kind)

);

CREATE TABLE transactions (

    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    idempotency_key TEXT NOT NULL,
    reference TEXT,
    type TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT transactions_idempotency_key_unique UNIQUE (idempotency_key),
    CONSTRAINT transactions_type_valid CHECK (type IN ('DEPOSIT', 'HOLD', 'RELEASE', 'SETTLEMENT'))

);

CREATE TABLE entries (

    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    transaction_id BIGINT NOT NULL,
    account_id BIGINT NOT NULL,
    amount BIGINT NOT NULL,

    CONSTRAINT entries_amount_non_zero CHECK (amount <> 0),
    CONSTRAINT entries_transaction_fk FOREIGN KEY (transaction_id) REFERENCES transactions(id),
    CONSTRAINT entries_account_fk FOREIGN KEY (account_id) REFERENCES accounts(id)

);

CREATE INDEX entries_account_id_idx ON entries (account_id);
CREATE INDEX entries_transaction_id_idx ON entries (transaction_id);