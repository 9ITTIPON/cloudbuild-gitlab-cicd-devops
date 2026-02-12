#!/usr/bin/env python3
"""
Simple ETL Demo Application
Demonstrates a basic Extract-Transform-Load workflow for Cloud Build
"""

import json
import sys
from datetime import datetime
from typing import Dict, List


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
                # Add processing timestamp
                enriched = {
                    **record,
                    "processed_at": self.timestamp,
                    "amount_usd": record["amount"],
                    "amount_thb": record["amount"] * 35,  # Simulate currency conversion
                }
                transformed.append(enriched)
        
        print(f"   ✓ Transformed {len(transformed)} records (filtered out {len(data) - len(transformed)})")
        return transformed
    
    def load(self, data: List[Dict]) -> str:
        """Load: Save processed data (to file for demo)"""
        print(f"[{self.timestamp}] 📤 LOAD: Saving processed data")
        
        output = {
            "pipeline_run": self.timestamp,
            "source": self.source,
            "record_count": len(data),
            "total_amount_usd": sum(r["amount_usd"] for r in data),
            "total_amount_thb": sum(r["amount_thb"] for r in data),
            "records": data,
        }
        
        output_file = f"output/etl_result_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
        
        # Create output directory if not exists
        import os
        os.makedirs("output", exist_ok=True)
        
        with open(output_file, "w") as f:
            json.dump(output, f, indent=2)
        
        print(f"   ✓ Saved to {output_file}")
        return output_file
    
    def run(self) -> bool:
        """Execute full ETL pipeline"""
        print("=" * 60)
        print("🚀 Starting ETL Pipeline")
        print("=" * 60)
        
        try:
            # ETL steps
            raw_data = self.extract()
            clean_data = self.transform(raw_data)
            output_path = self.load(clean_data)
            
            print("=" * 60)
            print("✅ ETL Pipeline completed successfully!")
            print(f"📊 Summary:")
            print(f"   - Records processed: {len(clean_data)}")
            print(f"   - Output file: {output_path}")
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
    
    pipeline = ETLPipeline(source=source)
    success = pipeline.run()
    
    # Exit with appropriate code
    sys.exit(0 if success else 1)


if __name__ == "__main__":
    main()
