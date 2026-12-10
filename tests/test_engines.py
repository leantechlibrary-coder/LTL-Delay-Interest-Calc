"""check_engines.py（計算エンジンの検証）を pytest からも実行する"""
import check_engines


def test_engines_match():
    assert check_engines.main() == 0
