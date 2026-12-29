# Electrical supply and instruments

<p class="lead">This page explains where a vehicle's electricity comes from, how the battery is kept charged and what the electrical readings and warning lamps on the dashboard mean.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="Combustion-engine cars and vans">Car</span>
<span class="badge yes" title="Diesel trucks">Truck</span>
<span class="badge yes" title="Diesel tractors">Tractor</span>
</div>

## Battery and alternator

A combustion engine needs to be turning before it can burn fuel and keep itself turning. When the driver starts the engine, a powerful electric motor called the **starter motor** turns the crankshaft until combustion can take over. The energy for this comes from the battery.

Once the engine is running, it turns an electrical generator called an **[alternator](glossary.md#alternator)**, usually through a belt. The alternator supplies the electrical equipment and replaces the energy taken from the battery during starting. The battery remains connected: it can supply extra current whenever the alternator cannot keep up with demand.

<details><summary>Why not combine the starter motor and alternator?</summary>

An electric machine can convert electrical energy into rotation as a motor, or rotation into electrical energy as a generator. However, a conventional starter and alternator are designed for very different jobs.

The starter must produce enough torque to overcome engine compression and friction for a few seconds. Its small pinion engages the much larger gear around the flywheel, multiplying the torque delivered to the crankshaft. It disengages once the engine starts to avoid being driven at excessive speed.

The alternator, by contrast, must generate electricity continuously. Its belt drive turns it faster than the engine so it can supply electricity even at idle. Using it to start the engine would require a machine and belt drive capable of transmitting much greater torque at low speed, as well as electronics that allow it to operate as a motor.

Many [mild hybrids](glossary.md#mild-hybrid) use a **belt starter-generator (BSG)** in place of the conventional alternator, often operating at 48 V. It can restart the engine, recover energy during deceleration and assist the engine during acceleration. Some vehicles retain a separate starter for cold starts.

An **integrated starter-generator (ISG)** can instead be coupled directly to the crankshaft or integrated into the drivetrain, allowing higher torque without relying on a belt.

<span class="sources">[DENSO: starters and alternators](https://www.denso-am.eu/products/rotating-electrics) · [Valeo: 48 V belt starter-generator](https://www.valeo.com/en/catalogue/pts/48v-belt-starter-generator-ibsg/) · [Autocar: belt starter-generators and cold starting](https://www.autocarpro.in/feature/tech-talk-why-is-a-beltintegrated-startergenerator-important-for-mild-hybrids-56763)</span>

</details>

With the engine stopped, the battery is the only source of electrical energy in a conventional vehicle. Even with the ignition switched off, equipment such as the alarm and some computers can draw a small current. Leaving the lights on or parking for a long time can therefore leave too little energy to start the engine again.

<span id="how-the-alternator-generates-electricity"></span>

The alternator's voltage regulator adjusts its output to maintain a suitable voltage as engine speed and electrical demand change. See [How the alternator generates electricity](electronics-basics.md#how-the-alternator-generates-electricity) for an illustration of its internal operation.

At low engine speeds, particularly at idle, the alternator's maximum output is usually lower than at higher speeds. If the lights, heaters and other equipment together need more current than it can supply, the battery provides the difference and gradually discharges, even though the engine is running.

### Why the voltage changes

A 12 V battery is not always at exactly 12 V. A fully charged lead-acid battery that has been disconnected from charging and allowed to rest typically measures around 12.6 V.

When the starter motor turns the engine, it may draw hundreds of amperes. Even the small internal resistance of the battery causes a substantial voltage drop at such a high current. Resistance in the cables and connections further reduces the voltage available at the starter. As soon as the starter switches off, the battery voltage rises again.

Once the engine starts, the alternator raises the electrical system's voltage above the battery's resting voltage. This drives current into the battery, reversing the chemical reactions that took place while it was discharging.

| Situation | Example voltage in a 12 V system |
| --- | --- |
| Engine off, charged and rested lead-acid battery | About 12.6 V |
| Starter turning the engine | Around 10 V, sometimes briefly lower |
| Engine running, conventional charging system | About 13.5–14.8 V |
| Electrical demand exceeds alternator output | Falls towards the battery's discharge voltage |

These are illustrative values, not universal fault thresholds. Battery chemistry, temperature, condition and the charging system all affect the readings.

<details><summary>Smart charging</summary>

A conventional regulator aims to maintain a suitable charging voltage. Some modern vehicles also monitor the battery's temperature and estimated state of charge, and a computer decides what charging voltage to request.

For example, the system may reduce alternator output during acceleration, then increase it while the driver slows down with the engine still connected to the wheels. This shifts some of the work of generating electricity to a time when the vehicle's motion can help turn the alternator. It is a modest form of energy recovery, not the high-power [regenerative braking](electric-and-hybrid.md#getting-energy-back-when-slowing-down) of an electric vehicle.

</details>

<span class="sources">[DENSO: starting-system voltage and current](https://www.denso-am.eu/news/starter-troubleshooting) · [HELLA: modern charging regulators](https://www.hella.com/techworld/en/technical/car-electronics-and-electrics/starting-and-charging-system/checking-an-alternator-regulator/)</span>

## What uses the electricity?

Electrical power is voltage multiplied by current. A 140 W appliance supplied at 14 V draws 10 A. Equipment that needs ten times as much power draws ten times as much current at the same voltage. High currents heat wires and connections, which is why starters and other powerful electrical equipment need particularly thick cables.

Different devices use very different amounts of power. The following values are approximate examples for a conventional passenger car; they are not maximum currents or fuse ratings.

| Equipment | Electrical power | Approximate current |
| --- | ---: | ---: |
| Pair of halogen dipped-beam lamps | 110 W | 8 A |
| Heated seat | 50–100 W | 4–7 A |
| Heated rear window | 120–240 W | 9–17 A |
| Cabin blower | 150–250 W | 11–18 A |
| Electric power steering during a demanding manoeuvre | Up to about 1 kW | Up to 70 A |
| Starter motor while cranking | Around 1–3 kW | Around 100–300 A |

The currents in the table assume approximately 14 V, except for the starter, which is calculated at approximately 10 V. Actual demand varies with the design and operating conditions.

The starter uses a great deal of power, but only for a few seconds. A heated rear window and cabin blower may use much less power individually, yet consume more energy over a long journey because they operate for much longer.

Not every powered accessory runs on electricity. A conventional air-conditioning compressor is often driven directly by the engine through a belt, and cabin heating in a warm combustion-engine vehicle normally uses heat from the engine coolant. The blower still uses electricity. See [Climate control](climate-control.md) for how these systems work.

<span class="sources">[VARTA: electrical consumers in cars](https://www.varta-automotive.com/en/knowledge/articles/article-details/these-devices-drain-the-battery) · [DCR: examples of automotive electrical loads](https://www.dcr-autoelectrics.co.uk/live-converter.html)</span>

### The cost of generating electricity

A passenger-car alternator rated at 150 A can deliver about 2.1 kW at 14 V when turning fast enough. It requires more mechanical power than this from the engine because some energy is lost as heat.

When electrical demand increases, more current flows through the alternator's coils. The resulting magnetic forces oppose the rotor's motion, so the engine must exert more torque to keep it turning. At idle, the engine controller may need to increase fuel delivery to maintain the same speed. Switching on a powerful electrical consumer can therefore increase engine load even when the vehicle is stationary.

The same principle works on a much larger scale when an electric vehicle's wheels turn its motor as a generator during [regenerative braking](electric-and-hybrid.md#getting-energy-back-when-slowing-down).

### 12 V and 24 V systems

Many heavy trucks use a 24 V electrical system, often with two 12 V batteries connected in series. Other trucks use 12 V systems.

Doubling the voltage halves the current needed to deliver the same power. For example, a 2.4 kW load needs 200 A at 12 V but only 100 A at 24 V. For the same cable resistance, halving the current reduces the heat produced in the cable to one quarter. This is useful on large vehicles with powerful starters, substantial electrical equipment and long cable runs.

A 24 V vehicle needs a suitable charging system and equipment rated for that voltage, rather than simply a second battery added to a 12 V system.

<details><summary>Electrical equipment while a truck is parked</summary>

A long-distance truck driver may spend the night in the cab with the engine stopped, using lights, a refrigerator and other equipment. Some trucks have separate battery sets for starting and for cab equipment. The latter can discharge without using up the energy reserved for starting the engine the next morning.

</details>

<span class="sources">[DENSO: 24 V heavy-duty alternators](https://www.denso-am.eu/news/denso-heavy-duty-brushless-alternators) · [Volvo Trucks: separate starter and cab batteries](https://www.volvotrucks.com/en-en/news-stories/press-releases/2017/dec/pressrelease-171213.html)</span>

<details><summary>Why electric vehicles still have a low-voltage battery</summary>

An electric vehicle may have a traction battery operating at hundreds of volts, but still uses a much lower voltage supply for its lights, computers and many other accessories.

Higher voltages reduce the current needed to deliver a given amount of power, but require more insulation and protection against electric shock. While these trade-offs are worthwhile for a powerful traction motor, they bring little benefit to equipment such as lights and computers. Using a low-voltage supply also allows manufacturers to reuse components developed for conventional vehicles.

A DC/DC converter takes energy from the traction battery, reduces the voltage and recharges the auxiliary battery, replacing the alternator.

The auxiliary battery can also power the computers and switches that connect the high-voltage battery to the rest of the vehicle. A discharged auxiliary battery can therefore prevent an electric car from starting, even when its traction battery is fully charged.

See [Electric and hybrid vehicles](electric-and-hybrid.md).

<span class="sources">[US Department of Energy: components of an electric vehicle](https://afdc.energy.gov/vehicles/how-do-all-electric-cars-work)</span>

</details>

## Warning lamps

A gauge shows a quantity, such as the amount of fuel remaining or the [coolant temperature](cooling.md#controlling-engine-temperature). A warning lamp draws attention to a particular condition.

The battery symbol is a good example. When the engine is running, it generally indicates a problem with the charging system, not simply that the battery is low on charge. If the alternator stops generating electricity, the battery temporarily supplies the equipment instead. As it discharges, the voltage eventually falls too far for the engine's computers and other equipment to operate.

Many warning lamps illuminate briefly when the ignition is switched on. This lets the driver see that the lamps work. Some also illuminate because the condition they monitor is normal only once the engine starts: there may be no oil pressure or alternator output while the engine is stopped.

In modern vehicles, the computer responsible for a particular system can detect a fault and send a message over the [CAN bus](glossary.md#can-bus) to the instrument cluster. The check-engine lamp, for example, indicates that an engine or emissions-related fault has been detected. The lamp alone does not identify the faulty component; more detailed diagnostic information can be read from the relevant computer.

Heavy trucks often have additional general warning lamps, including a red stop lamp and an amber warning lamp, to distinguish conditions of different urgency. A red warning commonly calls for stopping as soon as it is safe, while an amber warning commonly calls for attention. The precise meaning depends on the symbol and the vehicle's handbook.

<span class="sources">[DENSO: charging warning lamps](https://www.denso-am.eu/news/alternator-troubleshooting)</span>

## Engine hours

A tractor can spend an entire day operating a stationary machine through its [PTO](implements.md). Its [odometer](position.md#distance-and-time) would hardly change, even though the engine has been running, oil has been circulating and moving parts have been wearing.

That is why tractors and many trucks have an **hour meter**. It records engine operating time rather than distance travelled. Maintenance such as changing the engine oil can be scheduled in operating hours, including time spent idling or powering equipment while stationary.

<span class="sources">[John Deere: maintenance service intervals](https://techinfo-omview.apps-prod-vpn.us.e06.c01.johndeerecloud.com/legacy/cceomview/omlvu25575_h2/Output/OMLVU25575_H29.html)</span>

## What Carlito simulates

| Reading or indicator | How it is obtained |
| --- | --- |
| Battery voltage | A model of a 12 V supply whose charging voltage falls slightly as more lamps are switched on. |
| Engine hours | Time accumulated with the key in the Ignition position, displayed on trucks and tractors. |
| Charging and engine fault lamps | Commands from sloppyCAN, rather than automatic fault diagnosis. |

<details><summary>Model parameters and limitations</summary>

Carlito reports 12.6 V with the engine off and 14.2 V with the key in Ignition, minus up to 0.6 V according to the proportion of fitted lamp power switched on. This is a simplified model shared by the ground vehicles, not a separate 24 V model for heavy trucks.

Battery charge, cranking voltage, alternator speed and output limits, other electrical loads, battery depletion and the mechanical load of generating electricity are not modelled here. The voltage consequently stays between 12.6 and 14.2 V and cannot reach the 11.5 V low-voltage threshold in normal operation. The charging warning lamp is controlled separately by sloppyCAN.

The hour meter advances by elapsed time while the key is in Ignition and resets to zero when the vehicle respawns.

See [simulation parameters](simulation.md#fuel-coolant-battery-and-air).

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `battery` | out | V | Modelled supply voltage; low-voltage threshold at 11.5 V. |
| `engine_hours` | out | h | Accumulated operating time (truck and tractor). |
| `checkEngine`, `battery` | in | flag | Check-engine and charging warning lamp commands. |
| `red_stop`, `amber_warn` | in | flag | Truck fault lamp commands. |

The two signals named `battery` are independent: one reports a voltage from Carlito to sloppyCAN, while the other sends a lamp command in the opposite direction.

## Related

The fuel, cooling and truck air systems have their own pages:

<span id="fuel"></span>

- [Fuel](fuel.md): fuel consumption, fuel cut-off and the fuel gauge.

<span id="how-much-is-burned"></span>

- [How much is burned](fuel.md#how-much-is-burned).

<span id="the-tank-and-the-gauge"></span>

- [The tank and the gauge](fuel.md#the-tank-and-the-gauge).

<span id="coolant"></span>

- [Engine cooling](cooling.md): radiator, coolant and thermostat.
- [Climate control](climate-control.md): cabin heating, air conditioning and heat pumps.

<span id="a-trucks-air"></span>

- [Compressed-air supply](truck-air.md): compressor, air reservoirs and the pressure gauges.

<span id="engine-load"></span>

- [Engine load](engine.md#engine-load): how engine load differs from accelerator position.
- [Electrical and electronic engineering basics](electronics-basics.md): sensors and the information used by vehicle computers.
