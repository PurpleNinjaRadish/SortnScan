import unittest

from gpio_chip import choose


class ChooseTest(unittest.TestCase):
    def test_pi_3_main_chip(self):
        self.assertEqual(choose([(0, "pinctrl-bcm2835"), (1, "raspberrypi-exp-gpio")]), 0)

    def test_pi_4(self):
        self.assertEqual(choose([(1, "raspberrypi-exp-gpio"), (0, "pinctrl-bcm2711")]), 0)

    def test_pi_5_prefers_rp1(self):
        self.assertEqual(choose([(0, "gpio-brcmstb@107d508500"), (4, "pinctrl-rp1")]), 4)

    def test_nothing_matching(self):
        self.assertIsNone(choose([(0, "something-else")]))


if __name__ == "__main__":
    unittest.main()
