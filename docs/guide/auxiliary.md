[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Electrical supply and instruments

<p class="lead">This page explains the battery, alternator, electrical consumers and warning lamps.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="Combustion-engine cars and vans">Car</span>
<span class="badge yes" title="Diesel trucks">Truck</span>
<span class="badge yes" title="Diesel tractors">Tractor</span>
</div>

## Battery and alternator

The battery has two important jobs: to supply the large current needed by the starter motor, and to power equipment while the engine is stopped. Once the engine is running, an **[alternator](glossary.md#alternator)** normally supplies the electrical equipment and recharges the battery.

The alternator is a generator, usually turned by a belt from the engine. A rotating electromagnet creates a changing magnetic field in stationary coils, generating alternating current. Diodes convert this to direct current for the battery and the vehicle's electrical system.

The faster the alternator turns, the more voltage it could generate for the same magnetic field. A voltage regulator therefore changes the current through the rotating electromagnet. If the voltage rises above its target, it weakens the magnetic field; if the voltage falls, it strengthens the field. This is a feedback control loop, similar in principle to the engine's [idle control](engine.md#idling).

[ILLUSTRATION PLACEHOLDER] Alternator and voltage regulator: belt, rotating field winding, stationary coils, rectifier, battery and electrical loads; show regulator sensing voltage and varying field current.

An alternator does not produce its rated current at all speeds. At idle, it may not be able to supply all the equipment at once. The battery then supplies the difference. When the engine turns faster or electrical demand falls, the alternator can recharge it. Modern charging systems may also deliberately vary voltage to manage charging, battery temperature and engine load.

<span class="sources">[HELLA: charging system operation](https://www.hella.com/techworld/sg/technical/car-electronics-and-electrics/starting-and-charging-system/service-work-on-the-charging-system/) · [DENSO: alternator troubleshooting](https://www.denso-am.eu/news/alternator-troubleshooting)</span>

### Why the voltage changes

A nominal 12 V system is not always at 12 V. A fully charged lead-acid battery, with no load and time to rest, is typically around 12.6 V. To recharge it, the alternator must supply a voltage above its resting voltage.

| Situation | Illustrative voltage in a 12 V car |
| --- | --- |
| Engine off, battery charged and rested | About 12.6 V |
| Starter turning the engine | Often around 10 V; may briefly fall lower |
| Engine running with conventional charging | About 13.5–14.8 V |
| Heavy electrical load at low RPM | May fall towards battery voltage if the alternator cannot keep up |

Cranking causes a particularly large voltage drop. The starter motor is trying to turn a stationary engine against friction and compression. Hundreds of amperes may flow. Even the battery's small internal resistance and the resistance of its cables cause a noticeable voltage drop at such high current. As soon as the starter disconnects, the voltage recovers. Around 9.6 V at room temperature is a common diagnostic reference during cranking, not a universal operating limit.

Many modern vehicles use smart charging, so the voltage can vary outside the conventional charging range during normal operation. Electronics are designed to cope with these variations and brief electrical transients.

Heavy trucks often use a 24 V electrical system with two 12 V batteries connected in series. At twice the voltage, the same electrical power requires half the current, which reduces losses in the wiring for the same cable resistance. Charging and cranking voltages are correspondingly higher; some trucks use 12 V systems instead.

<span class="sources">[DENSO: starter voltage and current testing](https://www.denso-am.eu/news/starter-troubleshooting) · [DENSO: 24 V heavy-duty alternators](https://www.denso-am.eu/news/denso-heavy-duty-brushless-alternators)</span>

## What uses the electricity?

Electrical power is voltage multiplied by current. A 140 W consumer on a 14 V supply draws about 10 A. A 1.4 kW consumer needs about 100 A at the same voltage, which is why powerful equipment needs thick cables.

Here are representative orders of magnitude for a conventional 12 V passenger car. Actual figures vary with vehicle, operating mode and equipment; these are not fuse ratings. The approximate currents are calculated at 14 V except for the starter, which operates at a lower voltage.

| Equipment | Approximate electrical power | Approximate current |
| --- | ---: | ---: |
| Interior LED lights and small electronics | 5–20 W | 0.4–1.4 A |
| Fuel pump | 50–100 W | 4–7 A |
| Pair of halogen dipped-beam lamps | 110 W | 8 A |
| Windscreen wipers | 80–150 W | 6–11 A |
| Heated rear window | 120–240 W | 9–17 A |
| Heated seats | 50–100 W each | 4–7 A each |
| Cabin blower | 100–250 W | 7–18 A |
| Engine management and associated electronics | Up to about 200 W | Up to 14 A |
| Radiator fan | 150–800 W | 11–57 A |
| Electric power steering | Several hundred watts; up to around 1 kW during demanding manoeuvres | Up to around 70 A |
| Supplementary electrical cabin heater (if fitted) | Hundreds of watts to about 1 kW or more | Tens of amperes |
| Starter motor | Roughly 1–3 kW electrical input, with higher brief peaks | Roughly 100–300 A or more while cranking |

The starter is one of the biggest individual loads, but it normally runs for only a few seconds. The cabin blower, heated windows and radiator fan can run for minutes or hours. Several large loads together can exceed the output of a small alternator at idle.

A passenger-car alternator may be rated at roughly 80–150 A, with larger units rated for 200 A or more. A 150 A alternator at 14 V can supply about 2.1 kW electrically at its rated output. It takes more mechanical power from the engine than this because the conversion is not perfect. The more electrical current it produces, the more torque the engine must provide to keep it turning. Electricity from a running combustion engine is not free.

The conventional belt-driven air-conditioning compressor is a **mechanical** load, not primarily a 12 V electrical load. The blower and other electrical parts of the air conditioner still use electricity. Similarly, most cabin heat in a combustion-engine car comes from hot coolant, not an electric heater. See [Climate control](climate-control.md) for the difference between engine heat, resistance heaters and heat pumps.

<span class="sources">[VARTA: examples of vehicle electrical loads](https://www.varta-automotive.com/en-gb/knowledge/articles/article-details/electrical-consumers-in-cars---how-much-power-do-they-use) · [DCR: typical electrical loads](https://www.dcr-autoelectrics.co.uk/live-converter.html) · [Delco Remy: 150 and 200 A alternators](https://www.delcoremy.com/find-a-part/product-xref/35/101211-8060)</span>

## Warning lamps

A gauge shows a quantity; a warning lamp calls the driver's attention to a condition. The battery symbol, for example, usually warns of a charging-system problem when the engine is running, not simply a low state of charge. If the alternator stops supplying current, the vehicle may continue running on its battery for a time before the voltage falls too far.

Many vehicles briefly illuminate warning lamps when the ignition is switched on, both to check the lamps and because some monitored conditions are not yet normal (for example, oil pressure before the engine starts).

The check-engine lamp reports a detected engine or emissions-related fault. Heavy trucks can also have separate red stop and amber warning lamps. The electronic control units may send messages over the [CAN bus](glossary.md#can-bus) to instruct the instrument cluster to display them.

A red warning often requires stopping as soon as it is safe, while amber commonly indicates a condition requiring attention. The meaning and required response depend on the particular symbol and the vehicle's handbook.

## Engine hours

A tractor can spend a day operating a stationary machine through its PTO. Its odometer would hardly change, even though its engine has been working. That is why tractors and many trucks have an **hour meter**, which records engine running time and helps determine when servicing is due.

## What Carlito simulates

| System | Model |
| --- | --- |
| Battery voltage | Resting voltage with engine stopped; charging voltage reduced by simulated lamp load when running. |
| Engine hours | Accumulated running time. |
| Warning lamps | External commands from sloppyCAN, rather than automatic fault diagnosis. |

<details><summary>Model parameters and limitations</summary>

Battery voltage is 12.6 V with the engine off and 14.2 V while running, minus up to 0.6 V according to the fitted lamps lit, weighted by their power. The model does not simulate battery charge, cranking voltage, alternator output limits, other electrical loads or battery depletion, and does not reach its 11.5 V warning threshold in ordinary operation. Fault lamps such as the battery and check-engine indicators are controlled by sloppyCAN. See [simulation parameters](simulation.md#battery).

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `battery` | out | V | Modelled voltage; warning below 11.5 V. |
| `engine_hours` | out | h | Engine running time (truck and tractor). |
| `checkEngine`, `battery` | in | flag | Check-engine and charging warning lamps, set by sloppyCAN. |
| `red_stop`, `amber_warn` | in | flag | Truck fault lamps, set by sloppyCAN. |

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
- [Electrical and electronic engineering basics](electronics-basics.md)
