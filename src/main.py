#!/usr/bin/env python3
"""
Simple ETL Demo Application
Demonstrates a basic Extract-Transform-Load workflow for Cloud Build
Supports saving results to local JSON file and/or BigQuery
"""

import json
import os
import sys
from datetime import datetime
from typing import Dict, List, Optional

from google.cloud import bigquery
from google.cloud.exceptions import NotFound


# BigQuery config from environment variables
BQ_PROJECT = os.environ.get("BQ_PROJECT", "cloud-run-mini-devop")
BQ_DATASET = os.environ.get("BQ_DATASET", "etl_demo")
BQ_TABLE = os.environ.get("BQ_TABLE", "etl_results")

# Full BigQuery table reference
BQ_TABLE_REF = f"{BQ_PROJECT}.{BQ_DATASET}.{BQ_TABLE}"

# BigQuery table schema
BQ_SCHEMA = [
    bigquery.SchemaField("id", "INTEGER", mode="REQUIRED"),
    bigquery.SchemaField("customer", "STRING", mode="REQUIRED"),
    bigquery.SchemaField("amount", "INTEGER", mode="REQUIRED"),
    bigquery.SchemaField("status", "STRING", mode="REQUIRED"),
    bigquery.SchemaField("amount_usd", "INTEGER", mode="NULLABLE"),
    bigquery.SchemaField("amount_thb", "INTEGER", mode="NULLABLE"),
    bigquery.SchemaField("processed_at", "TIMESTAMP", mode="NULLABLE"),
    bigquery.SchemaField("pipeline_run", "TIMESTAMP", mode="NULLABLE"),
    bigquery.SchemaField("source", "STRING", mode="NULLABLE"),
]


class ETLPipeline:
    """Simple ETL pipeline for demonstration"""

    def __init__(self, source: str = "demo"):
        self.source = source
        self.timestamp = datetime.now().isoformat()

    def extract(self) -> List[Dict]:
        """Extract: Simulate reading data from a source"""
        print(f"[{self.timestamp}] 📥 EXTRACT: Reading data from {self.source}")

        # Simulated data
        raw_data = [
            {"id": 1, "customer": "Alice", "amount": 1500, "status": "completed"},
            {"id": 2, "customer": "Bob", "amount": 2500, "status": "pending"},
            {"id": 3, "customer": "Charlie", "amount": 3000, "status": "completed"},
            {"id": 4, "customer": "Diana", "amount": 500, "status": "failed"},
            {"id": 5, "customer": "Eve", "amount": 4500, "status": "completed"},
        ]

        print(f"   ✓ Extracted {len(raw_data)} records")
        return raw_data

    def transform(self, data: List[Dict]) -> List[Dict]:
        """Transform: Clean and enrich data"""
        print(f"[{self.timestamp}] 🔄 TRANSFORM: Processing data")

        transformed = []
        for record in data:
            # Only keep completed transactions
            if record["status"] == "completed":
                enriched = {
                    **record,
                    "processed_at": self.timestamp,
                    "amount_usd": record["amount"],
                    "amount_thb": record["amount"] * 35,  # Simulate currency conversion
                    "pipeline_run": self.timestamp,
                    "source": self.source,
                }
                transformed.append(enriched)

        print(f"   ✓ Transformed {len(transformed)} records (filtered out {len(data) - len(transformed)})")
        return transformed

    def load(self, data: List[Dict]) -> str:
        """Load: Save processed data to local JSON file"""
        print(f"[{self.timestamp}] 📤 LOAD: Saving processed data to file")

        output = {
            "pipeline_run": self.timestamp,
            "source": self.source,
            "record_count": len(data),
            "total_amount_usd": sum(r["amount_usd"] for r in data),
            "total_amount_thb": sum(r["amount_thb"] for r in data),
            "records": data,
        }

        output_file = f"output/etl_result_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
        os.makedirs("output", exist_ok=True)

        with open(output_file, "w") as f:
            json.dump(output, f, indent=2)

        print(f"   ✓ Saved to {output_file}")
        return output_file

    def load_to_bigquery(self, data: List[Dict], client: Optional[object] = None) -> int:
        """Load: Insert (APPEND) processed data into BigQuery table.

        Creates the dataset and table if they do not exist.
        Returns the number of rows inserted.
        """
        print(f"[{self.timestamp}] 📤 LOAD (BigQuery): Inserting {len(data)} rows → {BQ_TABLE_REF}")

        if client is None:
            client = bigquery.Client(project=BQ_PROJECT)

        # ── Ensure Dataset exists ─────────────────────────────────────────────
        try:
            client.get_dataset(BQ_DATASET)
        except NotFound:
            dataset = bigquery.Dataset(f"{BQ_PROJECT}.{BQ_DATASET}")
            dataset.location = os.environ.get("BQ_LOCATION", "asia-southeast1")
            client.create_dataset(dataset, exists_ok=True)
            print(f"   ✓ Dataset '{BQ_DATASET}' created")

        # ── Ensure Table exists ───────────────────────────────────────────────
        try:
            client.get_table(BQ_TABLE_REF)
        except NotFound:
            table = bigquery.Table(BQ_TABLE_REF, schema=BQ_SCHEMA)
            client.create_table(table, exists_ok=True)
            print(f"   ✓ Table '{BQ_TABLE}' created")

        # ── INSERT APPEND ─────────────────────────────────────────────────────
        errors = client.insert_rows_json(BQ_TABLE_REF, data)

        if errors:
            raise RuntimeError(f"BigQuery insert errors: {errors}")

        print(f"   ✓ Inserted {len(data)} rows into {BQ_TABLE_REF}")
        return len(data)

    def run(self, output_mode: str = "both") -> bool:
        """Execute full ETL pipeline.

        Args:
            output_mode: 'file'     – save JSON only
                         'bigquery' – save to BigQuery only
                         'both'     – save to both (default)
        """
        print("=" * 60)
        print("🚀 Starting ETL Pipeline")
        print("=" * 60)

        try:
            raw_data = self.extract()
            clean_data = self.transform(raw_data)

            output_file = None
            bq_rows = 0

            if output_mode in ("file", "both"):
                output_file = self.load(clean_data)

            if output_mode in ("bigquery", "both"):
                bq_rows = self.load_to_bigquery(clean_data)

            print("=" * 60)
            print("✅ ETL Pipeline completed successfully!")
            print("📊 Summary:")
            print(f"   - Records processed: {len(clean_data)}")
            if output_file:
                print(f"   - Output file: {output_file}")
            if bq_rows:
                print(f"   - BigQuery rows inserted: {bq_rows} → {BQ_TABLE_REF}")
            print("=" * 60)
            return True

        except Exception as e:
            print("=" * 60)
            print(f"❌ ETL Pipeline failed: {str(e)}")
            print("=" * 60)
            return False


def main():
    """Main entry point"""
    source = sys.argv[1] if len(sys.argv) > 1 else "demo"
    mode = sys.argv[2] if len(sys.argv) > 2 else "both"

    pipeline = ETLPipeline(source=source)
    success = pipeline.run(output_mode=mode)

    sys.exit(0 if success else 1)


if __name__ == "__main__":
    main()
