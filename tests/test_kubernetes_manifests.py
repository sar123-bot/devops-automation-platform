from pathlib import Path
import yaml


def test_kubernetes_manifests_are_valid_yaml():
    manifest_files = list(Path("kubernetes").rglob("*.yaml"))

    assert manifest_files, "No Kubernetes YAML files found"

    for manifest_file in manifest_files:
        with manifest_file.open() as file:
            documents = list(yaml.safe_load_all(file))

        assert documents, f"{manifest_file} is empty"

        for document in documents:
            assert isinstance(document, dict), (
                f"Invalid Kubernetes document: {manifest_file}"
            )
            assert "apiVersion" in document
            assert "kind" in document
            assert "metadata" in document
