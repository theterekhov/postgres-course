DROP TABLE IF EXISTS transfers;
DROP TABLE IF EXISTS accounts;

CREATE TABLE accounts (
  id integer PRIMARY KEY,
  owner text NOT NULL,
  balance numeric(12, 2) NOT NULL CHECK (balance >= 0)
);

INSERT INTO accounts (id, owner, balance) VALUES
  (1, 'Иван', 1000.00),
  (2, 'Мария', 500.00),
  (3, 'Пётр', 250.00);

CREATE TABLE transfers (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  from_account integer NOT NULL REFERENCES accounts (id),
  to_account integer NOT NULL REFERENCES accounts (id),
  amount numeric(12, 2) NOT NULL CHECK (amount > 0),
  created_at timestamptz NOT NULL DEFAULT now()
);

BEGIN;

UPDATE accounts SET balance = balance - 200 WHERE id = 1;
UPDATE accounts SET balance = balance + 200 WHERE id = 2;
INSERT INTO transfers (from_account, to_account, amount) VALUES (1, 2, 200);

COMMIT;

SELECT * FROM accounts ORDER BY id;
SELECT * FROM transfers;

BEGIN;

UPDATE accounts SET balance = balance - 10000 WHERE id = 2;

ROLLBACK;

SELECT * FROM accounts ORDER BY id;

BEGIN;

UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 3;

SAVEPOINT before_error;

INSERT INTO transfers (from_account, to_account, amount) VALUES (1, 3, -50);

ROLLBACK TO SAVEPOINT before_error;

INSERT INTO transfers (from_account, to_account, amount) VALUES (1, 3, 100);

COMMIT;

SELECT * FROM transfers ORDER BY id;
SELECT * FROM accounts ORDER BY id;
