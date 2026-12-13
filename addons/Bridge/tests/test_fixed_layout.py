import importlib.util
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

os.environ["QT_QPA_PLATFORM"] = "offscreen"
spec = importlib.util.spec_from_file_location("bridge_companion", Path(__file__).parents[1] / "companion.py")
bridge = importlib.util.module_from_spec(spec)
spec.loader.exec_module(bridge)


class FixedLayoutTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.app = bridge.QApplication.instance() or bridge.QApplication([])

    def setUp(self):
        self.config = {
            "CHARACTERS": ["Taylormade", "Socoxak", "Kickstart"],
            "CHARACTER_DISPLAY_ORDER": ["Kickstart", "Socoxak", "Taylormade"],
            "LEADER_NAME": "Taylormade",
            "BRIDGE_POS": {"x": 1920, "y": 1080, "width": 1920, "height": 1008},
            "SLOTS": {
                "Taylormade": {"x": 1920, "y": 0, "width": 1920, "height": 1080},
                "Socoxak": {"x": 0, "y": 0, "width": 1920, "height": 1080},
                "Kickstart": {"x": -1920, "y": 0, "width": 1920, "height": 1080},
            },
            "TRUST_MODES": {},
        }
        self.config_patch = patch.object(bridge, "CONFIG", self.config)
        self.config_patch.start()
        self.addCleanup(self.config_patch.stop)

    def test_fixed_positions_are_independent(self):
        hwnds = {"Taylormade": 1, "Socoxak": 2, "Kickstart": 3}

        def find_windows():
            bridge.character_hwnds = hwnds
            return hwnds

        with patch.object(bridge, "find_running_windows", side_effect=find_windows), \
             patch.object(bridge.win32gui, "IsWindow", return_value=True), \
             patch.object(bridge, "make_window_borderless"), \
             patch.object(bridge.win32gui, "GetWindowRect", return_value=(0, 0, 0, 0)), \
             patch.object(bridge.win32gui, "SetWindowPos") as move:
            bridge.apply_layout(4)
            self.assertEqual(len(move.call_args_list), 4)
            self.assertEqual(move.call_args_list[0].args[2:6], (1920, 0, 1920, 1080))
            self.assertEqual(move.call_args_list[1].args[2:6], (0, 0, 1920, 1080))
            self.assertEqual(move.call_args_list[2].args[2:6], (-1920, 0, 1920, 1080))
            self.assertEqual(move.call_args_list[3].args[2:6], (1920, 1080, 1920, 1008))
            self.assertFalse(move.call_args_list[3].args[6] & bridge.win32con.SWP_NOSIZE)

    def test_only_drifted_window_is_corrected(self):
        hwnds = {"Taylormade": 1, "Socoxak": 2, "Kickstart": 3}
        rects = {1: (1920, 0, 3840, 1080), 2: (0, 0, 1920, 1080),
                 3: (-1920, 0, -69, 1080), 4: (1920, 1080, 3840, 2088)}

        def find_windows():
            bridge.character_hwnds = hwnds
            return hwnds

        with patch.object(bridge, "find_running_windows", side_effect=find_windows), \
             patch.object(bridge.win32gui, "IsWindow", return_value=True), \
             patch.object(bridge, "make_window_borderless"), \
             patch.object(bridge.win32gui, "GetWindowRect", side_effect=rects.get), \
             patch.object(bridge.win32gui, "SetWindowPos") as move:
            bridge.apply_layout(4)
            move.assert_called_once()
            self.assertEqual(move.call_args.args[0], 3)
            self.assertEqual(move.call_args.args[2:6], (-1920, 0, 1920, 1080))

    def test_switch_focus_does_not_move_windows(self):
        with patch.object(bridge.UnifiedWorker, "start"), \
             patch.object(bridge, "find_running_windows", return_value={"Socoxak": 2}), \
             patch.object(bridge, "force_foreground_window") as focus, \
             patch.object(bridge, "apply_layout") as layout:
            window = bridge.MasterControlGUI()
            window.handle_character_focus("Socoxak")
            focus.assert_called_once_with(2)
            layout.assert_not_called()
            window.close()

    def test_swap_button_moves_windows_columns_and_persists(self):
        hwnds = {"Taylormade": 1, "Socoxak": 2, "Kickstart": 3}

        def find_windows():
            bridge.character_hwnds = hwnds
            return hwnds

        with tempfile.TemporaryDirectory() as directory, \
             patch.object(bridge, "CONFIG_FILE", str(Path(directory) / "config.json")), \
             patch.object(bridge.UnifiedWorker, "start"), \
             patch.object(bridge, "find_running_windows", side_effect=find_windows), \
             patch.object(bridge.win32gui, "IsWindow", return_value=True), \
             patch.object(bridge, "make_window_borderless"), \
             patch.object(bridge.win32gui, "GetWindowRect", return_value=(0, 0, 0, 0)), \
             patch.object(bridge.win32gui, "SetWindowPos") as move:
            window = bridge.MasterControlGUI()
            window.swap_buttons[("Kickstart", "Taylormade")].click()

            expected_order = ["Taylormade", "Socoxak", "Kickstart"]
            self.assertEqual(window.character_order, expected_order)
            self.assertEqual(
                [window.cols_layout.itemAt(i).widget() for i in range(3)],
                [window.character_columns[char] for char in expected_order],
            )
            self.assertEqual(move.call_args_list[0].args[2:6], (-1920, 0, 1920, 1080))
            self.assertEqual(move.call_args_list[1].args[2:6], (0, 0, 1920, 1080))
            self.assertEqual(move.call_args_list[2].args[2:6], (1920, 0, 1920, 1080))
            self.assertEqual(move.call_args_list[3].args[2:6], (1920, 1080, 1920, 1008))
            saved = bridge.load_config()
            self.assertEqual(saved["CHARACTER_DISPLAY_ORDER"], expected_order)
            self.assertEqual(saved["SLOTS"], self.config["SLOTS"])
            window.close()

            with patch.object(bridge, "CONFIG", saved):
                reopened = bridge.MasterControlGUI()
                self.assertEqual(reopened.character_order, expected_order)
                reopened.close()

    def test_each_pair_can_swap_after_a_previous_swap(self):
        with patch.object(bridge.UnifiedWorker, "start"), \
             patch.object(bridge, "save_config", return_value=True), \
             patch.object(bridge, "apply_layout"):
            window = bridge.MasterControlGUI()
            for first, second in [("Kickstart", "Socoxak"), ("Socoxak", "Taylormade"),
                                  ("Taylormade", "Kickstart")]:
                previous_order = window.character_order.copy()
                previous_slots = self.config["SLOTS"].copy()
                window.swap_buttons[(first, second)].click()
                self.assertEqual(window.character_order.index(first), previous_order.index(second))
                self.assertEqual(window.character_order.index(second), previous_order.index(first))
                self.assertEqual(self.config["SLOTS"][first], previous_slots[second])
                self.assertEqual(self.config["SLOTS"][second], previous_slots[first])
            self.assertEqual(self.config["LEADER_NAME"], "Taylormade")
            window.close()

    def test_swap_rejects_missing_coordinates_or_save_failure(self):
        with patch.object(bridge.UnifiedWorker, "start"), \
             patch.object(bridge, "save_config", return_value=False) as save, \
             patch.object(bridge, "apply_layout") as layout:
            window = bridge.MasterControlGUI()
            original_order = window.character_order.copy()
            original_slots = self.config["SLOTS"].copy()

            window.swap_buttons[("Kickstart", "Taylormade")].click()
            self.assertEqual(window.character_order, original_order)
            self.assertEqual(self.config["SLOTS"], original_slots)
            self.assertIn("layout unchanged", window.log_box.toPlainText())
            layout.assert_not_called()

            del self.config["SLOTS"]["Kickstart"]
            save.reset_mock()
            window.swap_buttons[("Kickstart", "Socoxak")].click()
            save.assert_not_called()
            self.assertEqual(window.character_order, original_order)
            self.assertIn("both need window coordinates", window.log_box.toPlainText())
            window.close()

    def test_action_buttons_use_two_rows_and_keep_full_command_targets(self):
        with patch.object(bridge.UnifiedWorker, "start"):
            window = bridge.MasterControlGUI()
            for char in self.config["CHARACTERS"]:
                rows = window.action_layouts[char]
                self.assertEqual(rows.count(), 2)
                for i in range(2):
                    self.assertEqual(rows.itemAt(i).widget().layout().count(), 4)
            self.assertEqual(window.char_buttons["Kickstart"].text(), "★ Sess")
            row = window.action_layouts["Socoxak"].itemAt(0).widget().layout()
            with patch.object(window, "queue_character_command") as queue:
                row.itemAt(2).widget().click()
                queue.assert_called_once_with("Socoxak", "//trust assist Taylormade", "Assist Tay")
            self.config["LEADER_NAME"] = "Kickstart"
            window.update_character_actions("Socoxak")
            row = window.action_layouts["Socoxak"].itemAt(0).widget().layout()
            with patch.object(window, "queue_character_command") as queue:
                row.itemAt(3).widget().click()
                queue.assert_called_once_with("Socoxak", "//trust follow Kickstart", "Follow Sess")
            window.close()

    def test_coordinate_settings_label_and_save_each_window(self):
        with patch.object(bridge, "save_config"):
            dialog = bridge.UnifiedSettingsDialog()
            labels = [label.text() for label in dialog.findChildren(bridge.QLabel)]
            self.assertIn("=== BRIDGE WINDOW ===", labels)
            self.assertIn("=== TAYLORMADE WINDOW ===", labels)
            dialog.inputs["BRIDGE_x"].setText("10")
            dialog.inputs["BRIDGE_width"].setText("1600")
            dialog.inputs["Taylormade_x"].setText("20")
            dialog.save_and_close()
            self.assertEqual(self.config["BRIDGE_POS"]["x"], 10)
            self.assertEqual(self.config["BRIDGE_POS"]["width"], 1600)
            self.assertEqual(self.config["SLOTS"]["Taylormade"]["x"], 20)
            self.assertEqual(self.config["SLOTS"]["Socoxak"]["x"], 0)


if __name__ == "__main__":
    unittest.main()
