# Wiring and power

## Two power supplies (keep them separate)

| Supply | Powers | Notes |
| --- | --- | --- |
| 6V, 5A (Facmogu adjustable set to **6.0V**, or a fixed 6V 5A like KEHIPI) | PCA9685 **V+** screw terminal, which feeds all servos | Set and check 6.0V on the display **before** connecting. Tape over the control. Use a barrel-to-screw-terminal adapter. |
| 5.1V 2.5A micro-USB (official Raspberry Pi supply or equal) | Raspberry Pi 3 A+ | Never power the servos from the Pi. |

Servos starting up cause voltage dips; on a shared supply those can reset the Pi mid-sort, which is why
MAULT's guide separates them. A breadboard power module is not a substitute: it can't supply 6V or several amps.
Use a power strip if you want one plug at the wall.

Supply checklist: 6V output, at least 3A (4 to 5A preferred), regulated/switching, center-positive.

## Raspberry Pi 3 Model A+ pins

| Part | Pi pin |
| --- | --- |
| PCA9685 SDA / SCL | pin 3 (GPIO 2) / pin 5 (GPIO 3) |
| PCA9685 VCC (logic) | **3.3V** (pin 1) |
| PCA9685 V+ (servo power) | 6V supply, not the Pi |
| IR sensor, module 1 / 2 / 3 | GPIO 17 / 27 / 22 |
| IR sensor, hopper | GPIO 23 |
| IR sensor power | **3.3V, never 5V** (Pi GPIO is not 5V tolerant) |
| Grounds | Pi GND, PCA9685 GND and 6V supply negative all joined |

Use female-to-female jumper wires between the Pi header, the PCA9685 and the sensors.

## PCA9685 servo channels (MAULT standard layout, channel offset 0)

| Module | Bottom | Paddle | Pusher |
| --- | --- | --- | --- |
| 1 | 0 | 1 | 2 |
| 2 | 3 | 4 | 5 |
| 3 | 6 | 7 | 8 |

Feeder (continuous 360° servo): **channel 15**. The controller addresses 5 modules in this layout, so the
feeder sits on 15 even with 3 modules built.

## Servos

- **Bottoms, paddles, pushers:** 9 positional **180°** servos (SG90 or MG90S 180°).
- **Feeder:** 1 **360° continuous-rotation** MG90S. Continuous servos can't hold an angle, so they can't
  replace the 180° ones.

## More than 5 modules

The Pi controller (pi-0.4.0 and later) drives up to 10 modules. Modules 6-10 need a second PCA9685 with its A0
address pad bridged (I2C address 0x41), chained on the same SDA/SCL and powered from the same servo supply, plus IR
sensors for modules 6-10 on GPIO 5, 6, 13, 19 and 26. Set "Modules on your sorter" in the app's Sort tab to match;
the app warns if the controller reports fewer.
