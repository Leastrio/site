---
title: Custom Car Dashboard
slug: car-dashboard
date: 2026-05-15
tags: [elixir, car]
---

Ive been nearing the completion of a project ive been most excited to finish: a multifunctional dashboard for my car.

This project sprouted as an idea back in December when I was looking at gadgets to add to my car and came across the [ScanGauge 3](https://www.scangauge.com/products/productsscangauge-iii/). It provides a wide range of vehicle telemetry, especially things like CVT temperatures that arent typically accessable anywhere on the car. I really wanted to get one, however the steep price of ***$270*** drew me away from it. So my next reasonable choice was to build my own, which in the end probably costed more than it wouldve to just buy one.

## The Start
My original idea was simple: to just display a few stats on a small screen.
- CVT Temperature
- Gear Ratio of my transmission (This one felt cool considering how CVTs work)
- Whatever else I could pull from the ECU that I thought would be useful

But as most projects I ended up adding a few more features like engine code scanning and full controls for auxiliary off-road lights.

![the gauges](https://cdn.leastr.io/image-k3ezc.webp)

## Tech Stack
I chose to build this project using Elixir as much as possible because im the most familiar with it. Even though Elixir is typically known for its strengths in distributed systems, it is quite capable in embedded aswell.

The primary libraries I used was Nerves which provides utilities to make these embedded systems and to deploy them to hardware. For the UI I used Scenic, which is a declarative UI framework built for fixed screen devices such as embedded. As for the physical hardware, I went with a *Raspberry Pi 4B* and their *Raspberry Pi 5-Inch Touch Display 2*.

To interface with my car, I chose to use the [OBDLink EX](https://www.obdlink.com/products/obdlink-ex/) which connects to the car's OBD-II port and allows me to pull info out of the CAN bus. It handles most of the lower level protocol stuff so I could worry about other things (However in the future I may look into CAN sniffing).

For the auxiliary lights, a friend designed a control board that allowed me to switch the lights using MOSFETs which also allow for dimming via PWM. 

### OBD
OBD-II is a protocol built on top of the CAN bus for providing diagnostic information to users. Its a very simple protocol, you query data and get data back. 

For example, to read the engine RPM you send *Mode 1* (live data) with the PID for RPM: `01 0C`. The ECU then responds with something like `41 0C 1A F8`. 
- `41` = response to Mode 01
- `0C` = the PID queried
- `1A F8` = the actual data bytes
Each PID has a formula that is defined in the OBD standard. For RPM its `((256 * A) + B) / 4`. Plugging in the example response through this formula we get `((256 * 26) + 248) / 4 = 1726 RPM`.

```bytes
41 0C 1A F8
labels: mode PID A B
RPM = ((256 * A) + B) / 4
unit: RPM
```

Standard OBD-II PIDs do not provide the information I wanted (CVT temperature and gear ratio), so I had to look into other ways such as Subaru's *SSM* (Subaru Select Monitor) protocol. SSM is Subaru's proprietary diagnostic system which is used by dealers to access more information from the ECU aswell as perform tests or reprogram modules. Luckily Subaru exposes part of SSM over OBD-II.

The only problem was that it being proprietary a lot of it is undocumented. Thankfully people online have done their own work and made lists of available commands. After lots of trial-and-error I found the right commands alongside the address for my transmission ECU. Once I got all of that sorted out I built a polling loop that grabs every gauge that I wanted, parses the data and then streams it right to my UI layer for real-time updates. Heres an example of how I request the cvt temps:

```elixir
# Switch to the transmission ECU header
{:ok, _} = send_msg(pid, "ATSH7E1")

# Request CVT temps and parse them
{:ok, data} = send_msg(pid, "2210D2")
<<0x62, 0x10, 0xD2, val>> = Base.decode16!(data)
cvt_temp = val - 50
```

```bytes
62 10 D2 7C
labels: response id id val
cvt_temp = val - 50
unit: °C
```

Engine code scanning followed a similar pattern however since that is a Mode 03 OBD-II command it wasnt as difficult. I ship a small SQLite database with the app that maps the diagnostic codes to something people can understand so that the dashboard can show exactly what it means.

### Aux Lighting
The lighting system was probably one of the more easier parts, it just took a while for the board to get designed and then all the parts to come. 

I designed a simple and efficient 2 byte protocol between the Raspberry Pi and the microcontroller on the custom board:

```
[cmd : 4 bits][channel : 4 bits][data : 8 bits]
```

For example, to set the brightness on channel 1 to 50% the command sent would be: `0x2180`


Each time a button is pressed on the dashboard the Pi builds a payload and sends it to the board mounted in the engine bay. Keeping the board in the engine bay allows me to avoid running any extra wires from the aux lights into the cabin through the firewall (which is a pain). 

I decided to have the microcontroller act as a "dumb" controller where it only executes commannd it receives. For example, if the Pi sets brightness while the lights are off, the state is stored on the board but not applied until the lights are turned on again, at which point the new brightness setting is used.

![aux light controller](https://cdn.leastr.io/image-y3oyq.webp)

---

This was quite a fun but lengthy project due to unexpected delays. Im still getting new ideas even though im still ironing out the final bugs and issues. Overall its one of the more useful projects ive built.

