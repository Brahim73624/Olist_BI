"""Load the supplied Olist CSV files into DuckDB's raw schema."""

from pathlib import Path

import duckdb


PROJECT_DIR = Path(__file__).resolve().parent
DATA_DIR = PROJECT_DIR / "data_BI"
DB_PATH = PROJECT_DIR / "ma_base.duckdb"


def main() -> None:
    csv_files = sorted(DATA_DIR.glob("olist_*_dataset.csv"))
    translation_csv = DATA_DIR / "product_category_name_translation.csv"
    if translation_csv.exists():
        csv_files.append(translation_csv)
    if not csv_files:
        raise FileNotFoundError(f"Aucun CSV trouvé dans {DATA_DIR}")

    with duckdb.connect(str(DB_PATH)) as connection:
        connection.execute("CREATE SCHEMA IF NOT EXISTS raw")
        for csv_file in csv_files:
            table_name = csv_file.stem
            # Bind the path as a value so spaces and quotes in paths are safe.
            connection.execute(
                f"CREATE OR REPLACE TABLE raw.{table_name} AS "
                "SELECT * FROM read_csv_auto(?, header = true, sample_size = -1)",
                [str(csv_file)],
            )
            row_count = connection.execute(
                f"SELECT COUNT(*) FROM raw.{table_name}"
            ).fetchone()[0]
            print(f"Chargé raw.{table_name} ({row_count:,} lignes)")

    print(f"Base prête : {DB_PATH}")


if __name__ == "__main__":
    main()
