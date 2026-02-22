"""
Unit tests for ETL pipeline (with BigQuery mock)
"""

import sys
import os
from unittest.mock import MagicMock, patch

# Add src to path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'src'))

# Patch google.cloud.bigquery BEFORE importing main so the module loads without creds
bigquery_mock = MagicMock()
sys.modules['google.cloud'] = MagicMock()
sys.modules['google.cloud.bigquery'] = bigquery_mock
sys.modules['google.cloud.exceptions'] = MagicMock()
bigquery_mock.SchemaField = MagicMock(return_value=MagicMock())
bigquery_mock.Client = MagicMock()
bigquery_mock.Dataset = MagicMock()
bigquery_mock.Table = MagicMock()

from main import ETLPipeline  # noqa: E402  (import after sys.modules patch)


def test_extract():
    """Test extract phase"""
    pipeline = ETLPipeline(source="test")
    data = pipeline.extract()

    assert len(data) > 0, "Should extract data"
    assert "id" in data[0], "Records should have id field"
    assert "amount" in data[0], "Records should have amount field"


def test_transform():
    """Test transform phase: only completed records should pass through"""
    pipeline = ETLPipeline(source="test")

    sample_data = [
        {"id": 1, "customer": "Test", "amount": 1000, "status": "completed"},
        {"id": 2, "customer": "Test2", "amount": 2000, "status": "failed"},
    ]

    transformed = pipeline.transform(sample_data)

    assert len(transformed) == 1, "Should filter out non-completed records"
    assert "amount_thb" in transformed[0], "Should add THB conversion"
    assert transformed[0]["amount_thb"] == 1000 * 35, "Should convert correctly"
    assert "pipeline_run" in transformed[0], "Should add pipeline_run"
    assert "source" in transformed[0], "Should add source"


def test_load_to_bigquery():
    """Test load_to_bigquery inserts rows and calls BigQuery client correctly"""
    pipeline = ETLPipeline(source="test")

    sample_data = [
        {
            "id": 1, "customer": "Alice", "amount": 1500, "status": "completed",
            "amount_usd": 1500, "amount_thb": 52500,
            "processed_at": "2026-01-01T00:00:00", "pipeline_run": "2026-01-01T00:00:00",
            "source": "test",
        }
    ]

    mock_client = MagicMock()
    mock_client.insert_rows_json.return_value = []  # No errors

    rows_inserted = pipeline.load_to_bigquery(sample_data, client=mock_client)

    mock_client.insert_rows_json.assert_called_once()
    assert rows_inserted == 1, "Should report 1 row inserted"


def test_load_to_bigquery_error_raises():
    """Test that BigQuery insert errors raise RuntimeError"""
    pipeline = ETLPipeline(source="test")

    mock_client = MagicMock()
    mock_client.insert_rows_json.return_value = [{"errors": "some error"}]

    try:
        pipeline.load_to_bigquery([{"id": 1}], client=mock_client)
        assert False, "Should have raised RuntimeError"
    except RuntimeError:
        pass  # Expected


def test_pipeline_run_file_mode():
    """Test full pipeline in file-only mode"""
    pipeline = ETLPipeline(source="test")
    success = pipeline.run(output_mode="file")
    assert success is True, "Pipeline should complete successfully in file mode"


def test_pipeline_run_bigquery_mode():
    """Test full pipeline in bigquery mode with mocked client"""
    pipeline = ETLPipeline(source="test")

    mock_client = MagicMock()
    mock_client.insert_rows_json.return_value = []

    with patch('main.bigquery.Client', return_value=mock_client):
        success = pipeline.run(output_mode="bigquery")

    assert success is True, "Pipeline should complete successfully in bigquery mode"
    mock_client.insert_rows_json.assert_called_once()


if __name__ == "__main__":
    import pytest
    pytest.main([__file__, "-v"])
