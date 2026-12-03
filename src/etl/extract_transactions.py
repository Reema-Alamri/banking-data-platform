import csv
import re
from io import StringIO
from pathlib import Path


SOURCE_FILE = Path(
    "/Users/reemaomar/Desktop/data/sql/transactions_inserts.sql"
)

OUTPUT_FILE = Path(
    "data/raw/core_banking/transactions.csv"
)


COLUMNS = [
    "transaction_id",
    "account_id",
    "merchant_id",
    "amount_usd",
    "transaction_date",
]


def extract_transactions():
    OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)

    transaction_count = 0

    with SOURCE_FILE.open("r", encoding="utf-8") as source, \
         OUTPUT_FILE.open("w", newline="", encoding="utf-8") as output:

        writer = csv.writer(output)
        writer.writerow(COLUMNS)

        for line in source:
            line = line.strip()

            if not line.startswith("INSERT INTO transactions"):
                continue

            match = re.search(r"VALUES\s*\((.*)\);$", line)

            if not match:
                continue

            values_text = match.group(1)

            reader = csv.reader(
                StringIO(values_text),
                delimiter=",",
                quotechar="'",
                skipinitialspace=True
            )

            values = next(reader)

            if len(values) != 5:
                raise ValueError(
                    f"Expected 5 values, found {len(values)}: {line}"
                )

            writer.writerow(values)
            transaction_count += 1

    print(f"✅ Extracted {transaction_count:,} transactions")
    print(f"📄 Output: {OUTPUT_FILE}")


if __name__ == "__main__":
    extract_transactions()
