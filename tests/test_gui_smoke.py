"""画面の起動確認（画面は出さない）。PyQt6 の更新で画面が壊れていないかを見る"""
from datetime import date

import pytest
from PyQt6.QtWidgets import QApplication, QMessageBox

import main


@pytest.fixture(scope="module")
def app():
    return QApplication.instance() or QApplication([])


def test_selftest_passes(app, tmp_path):
    log = tmp_path / "selftest.log"
    assert main.run_selftest(str(log)) == 0
    assert "selftest=OK" in log.read_text(encoding="utf-8")


def test_calculate_from_window(app):
    w = main.MainWindow()
    w.principal_edit.setText("1,000,000")
    w.rate_edit.setText("3")
    w.start_date_widget.set_date(date(2024, 1, 1))
    w.end_date_widget.set_date(date(2024, 12, 31))
    w.rb_leap_no.setChecked(True)  # 年365日日割特約
    w.on_calculate()
    assert w.lbl_delay.text() == "30,082 円"
    assert "遅延損害金: 30,082円" in w.detail_text.toPlainText()
    w.on_clear()
    assert w.lbl_delay.text() == "―"
    w.close()


def test_invalid_input_warns(app, monkeypatch):
    warnings = []
    monkeypatch.setattr(QMessageBox, "warning", lambda *a, **k: warnings.append(a))
    w = main.MainWindow()
    w.on_calculate()  # 元本が空
    assert warnings
    assert w.last_result is None
    w.close()


def test_about_dialog_builds(app):
    dlg = main.AboutDialog()
    assert dlg.windowTitle()
    dlg.close()
