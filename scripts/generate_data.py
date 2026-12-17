import csv
from pathlib import Path


DATA_DIR = Path(__file__).resolve().parent.parent / "data"

DATASETS = {
    "sales/orders.csv": [
        ["order_id", "product", "amount"],
        [1001, "Laptop", 1500],
        [1002, "Monitor", 350],
        [1003, "Keyboard", 100],
    ],
    "finance/transactions.csv": [
        ["transaction_id", "type", "amount"],
        [2001, "Revenue", 1950],
        [2002, "Expense", 800],
        [2003, "Tax", 200],
    ],
    "hr/employees.csv": [
        ["employee_id", "name", "salary"],
        [3001, "Employee A", 5000],
        [3002, "Employee B", 4500],
        [3003, "Employee C", 6000],
    ],
    "analytics/sales_summary.csv": [
        ["product", "total_revenue"],
        ["Laptop", 1500],
        ["Monitor", 350],
        ["Keyboard", 100],
    ],
}


def main():
    for relative_path, rows in DATASETS.items():
        file_path = DATA_DIR / relative_path

        file_path.parent.mkdir(
            parents=True,
            exist_ok=True
        )

        with file_path.open(
            "w",
            newline="",
            encoding="utf-8"
        ) as file:
            writer = csv.writer(file)
            writer.writerows(rows)

        print(f"Generated: {relative_path}")


if __name__ == "__main__":
    main()