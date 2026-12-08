"""Static checks for packages/ir_learner.yaml (no Home Assistant needed)."""
import pathlib
import re

import yaml

ROOT = pathlib.Path(__file__).resolve().parents[1]
PKG = ROOT / "packages" / "ir_learner.yaml"


class Loader(yaml.SafeLoader):
    """SafeLoader that tolerates Home Assistant tags."""


for tag in ("!include", "!include_dir_named", "!include_dir_merge_named", "!secret", "!input"):
    Loader.add_constructor(tag, lambda loader, node: None)


def load():
    return yaml.load(PKG.read_text(), Loader=Loader)


def test_top_level_domains():
    assert set(load()) == {"input_text", "input_boolean", "counter", "script", "automation", "template"}


def test_automation_ids_unique():
    ids = [a["id"] for a in load()["automation"]]
    assert len(ids) == len(set(ids))


def test_every_referenced_helper_is_defined():
    data = load()
    defined = {f"{dom}.{name}" for dom in ("input_text", "input_boolean", "counter", "script") for name in data[dom]}
    text = PKG.read_text()
    used = set(re.findall(r"\b(?:input_text|input_boolean|counter|script)\.ir_learn_[a-z_]+", text))
    missing = used - defined
    assert not missing, f"used but not defined: {sorted(missing)}"


def test_input_text_lengths_fit_home_assistant():
    for name, cfg in load()["input_text"].items():
        assert cfg.get("max", 100) <= 255, name


def test_capture_uses_raw_mqtt():
    capture = next(a for a in load()["automation"] if a["id"] == "ir_learner_capture")
    assert capture["triggers"][0]["trigger"] == "mqtt"


def test_dashboards_are_valid_yaml():
    for f in (ROOT / "dashboards").glob("*.yaml"):
        assert yaml.load(f.read_text(), Loader=Loader), f


def test_capture_ignores_repeated_codes():
    capture = next(a for a in load()["automation"] if a["id"] == "ir_learner_capture")
    text = yaml.safe_dump(capture)
    assert "ir_learner_code_seen" in text and "fresh" in text
    # learning state is checked inside the actions, after the code was remembered
    assert all(c.get("condition") == "template" for c in capture["conditions"])


def test_buttons_pin_their_entity_id():
    assert '"default_entity_id": "button." ~ uid' in PKG.read_text()
