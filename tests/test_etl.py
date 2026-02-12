"""
Unit tests for ETL pipeline
"""

import sys
import os

# Add src to path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'src'))

from main import ETLPipeline


def test_extract():
    """Test extract phase"""
    pipeline = ETLPipeline(source="test")
    data = pipeline.extract()
    
    assert len(data) > 0, "Should extract data"
    assert "id" in data[0], "Records should have id field"
    assert "amount" in data[0], "Records should have amount field"


def test_transform():
    """Test transform phase"""
    pipeline = ETLPipeline(source="test")
    
    sample_data = [
        {"id": 1, "customer": "Test", "amount": 1000, "status": "completed"},
        {"id": 2, "customer": "Test2", "amount": 2000, "status": "failed"},
    ]
    
    transformed = pipeline.transform(sample_data)
    
    assert len(transformed) == 1, "Should filter out non-completed records"
    assert "amount_thb" in transformed[0], "Should add THB conversion"
    assert transformed[0]["amount_thb"] == 1000 * 35, "Should convert correctly"


def test_pipeline_run():
    """Test full pipeline execution"""
    pipeline = ETLPipeline(source="test")
    success = pipeline.run()
    
    assert success is True, "Pipeline should complete successfully"


if __name__ == "__main__":
    # Run tests
    import pytest
    pytest.main([__file__, "-v"])
