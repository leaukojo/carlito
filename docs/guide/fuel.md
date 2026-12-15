[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Fuel

<p class="lead">This page explains fuel types, fuel delivery, consumption and fuel level measurement.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="Combustion-engine cars and vans">Car</span>
<span class="badge yes" title="Diesel trucks">Truck</span>
<span class="badge yes" title="Diesel tractors">Tractor</span>
</div>

## The tank and the gauge

Fuel is stored in a tank, often beneath the rear seats of a passenger car, where it is protected from impacts and separated from the heat of the engine. A [pump](mechanical-basics.md#pumps-and-compressors) sends it through a filter to the engine's fuel system. The [injectors](engine.md#changing-speed) meter the small quantities needed for combustion.

In a common fuel level sender, a float rises and falls on the surface of the fuel. Its arm moves a contact along a resistor. The changing resistance tells the electronics how high the fuel is in the tank. The gauge responds slowly so that fuel sloshing in a corner or on a hill does not make the needle swing.

![A tank-mounted electric pump sends fuel through a filter and fuel line to the injectors. Below, two views of the same float sender show its arm and electrical contact moving as the fuel level falls, with the corresponding dashboard gauge readings.](img/fuel-tank-gauge.svg)

<span class="sources">[Spectra Premium: fuel pump and sender assemblies](https://etraining.spectrapremium.com/en/trainings/fuel-delivery-system/fuel-pump-assemblies) · [Fuel gauge sender operation in a Plymouth service manual](https://charm.li/Plymouth/1992/Sundance%20L4-153%202.5L%20SOHC%20VIN%20W/Repair%20and%20Diagnosis/Powertrain%20Management/Fuel%20Delivery%20and%20Air%20Induction/Fuel%20Tank/Fuel%20Gauge%20Sender/Description%20and%20Operation/)</span>

<details><summary>Why does fuel need filtering?</summary>

Dirt can enter the tank during refuelling, and the fuel itself may already contain contaminants. Older metal tanks can also develop rust, while fuel stored for a long time can form deposits.

Modern injectors have tiny openings and precisely fitted moving parts. Small particles can block these openings, alter the shape of the fuel spray or damage the moving parts. This is particularly important in modern diesel engines, where fuel injection pressures can exceed 2,000 bar.

As contaminants accumulate in the filter, they gradually restrict the flow of fuel. An engine with a partially blocked filter may run normally at idle but struggle to produce power when accelerating or climbing a hill, because it cannot receive enough fuel.

| Vehicle | Typical filter arrangement |
|---|---|
| Older petrol cars | Separate, replaceable filter |
| Modern petrol cars | Often integrated into the fuel pump assembly, with no scheduled replacement |
| Diesel cars | Usually a periodically replaced filter |
| Diesel trucks and tractors | Replaceable filters, often with a water separator |

Replacing the fuel filter is a routine maintenance operation on most diesel vehicles, whereas many modern petrol cars can go their entire service life without a fuel filter replacement.

Diesel fuel also lubricates parts of the high-pressure injection system. Water can reduce this lubrication and cause corrosion. Many diesel vehicles therefore have a **water separator**, which collects water so that it can be drained before it reaches the injection system. Some have a dedicated dashboard warning lamp indicating that water has accumulated in the separator.

</details>

<details><summary>Is it bad to drive with an almost empty tank?</summary>

A common belief is that driving with an almost empty tank causes the engine to receive dirt that has settled at the bottom. However, the fuel pump normally draws fuel from near the bottom of the tank regardless of the fuel level.

There are other reasons to avoid running the tank dry:

- Electric fuel pumps rely on fuel flowing through them for cooling and lubrication. Drawing in air can cause overheating and wear.
- With very little fuel remaining, cornering or driving on a slope can temporarily uncover the fuel pickup. Many modern tanks contain baffles and a small reservoir around the pump to prevent this.
- Running out of diesel can introduce air into the fuel system. After refuelling, it may be necessary to remove this air and refill the fuel lines before the engine can restart, a procedure called **[priming](mechanical-basics.md#pumps-and-compressors)**.

In many fuel pump assemblies, a small **jet pump** replenishes the reservoir. A stream of pressurised fuel, supplied by the main pump or returning from the engine, passes through a nozzle and draws additional fuel from near the bottom of the tank into the reservoir. This allows the reservoir to fill even when the surrounding fuel level is below its rim.

![Cutaway of a baffled tank with fuel sloshing to one side. A jet pump uses returning fuel to draw fuel from the bottom of the tank into the reservoir surrounding the main electric pump.](img/fuel-tank-baffles.svg)

<span class="sources">[Aeromotive: fuel modules and jet pumps](https://aeromotiveinc.com/pages/fuel-modules-oem-tech-for-reliable-delivery)</span>

</details>

## Types of fuel

Petrol and diesel are traditionally made by refining crude oil, but they have different properties. Petrol evaporates readily and forms a mixture with air that can be ignited by a spark. Diesel is less volatile and is suited to an engine in which fuel is injected into hot, compressed air and ignites by itself.

A litre of diesel also contains more chemical energy than a litre of petrol (roughly 36 MJ compared with 31–32 MJ). How far a vehicle travels on a litre depends not only on the fuel, but also on how efficiently the engine turns that energy into work.

<details><summary>What happens if you use the wrong fuel?</summary>

**Petrol in a diesel engine.** Diesel fuel also lubricates moving parts inside the high-pressure injection pump and injectors. Petrol has poorer lubricating properties, so mixing it with diesel can cause excessive wear or even pump failure.

**Diesel in a petrol engine.** Diesel does not evaporate as readily as petrol, making it difficult to form the air–fuel mixture needed for spark ignition. The engine may [misfire](glossary.md#misfire), produce smoke or fail to start. Unburned fuel can also damage the catalytic converter.

Diesel filling nozzles are generally wider than petrol nozzles, making it difficult to put diesel into many petrol cars. The reverse mistake is easier.

In either case, the driver should not start the engine and should arrange to have the tank drained.

</details>

### Petrol grades and octane

There are also variations within each fuel type, because engines differ in their design and operating conditions.

Petrol grades differ in their **octane rating**, which measures resistance to [knock](engine.md#knock): the spontaneous ignition of unburned mixture ahead of the flame. Higher compression and higher turbocharger boost increase the risk of knock. A higher-octane fuel allows engineers to use such conditions to improve efficiency or extract more power from an engine of a given size.

A higher octane rating does not mean the fuel contains more energy. An engine can benefit from it only if its design or control system can make use of the greater resistance to knock.

<details><summary>What do 95 and 98 mean?</summary>

The numbers 95 and 98 on many European petrol pumps are **Research Octane Numbers (RON)**, measured using a standardised test engine.

The scale uses two reference fuels: iso-octane, which resists knock well and is assigned a rating of 100, and n-heptane, which knocks readily and is assigned a rating of 0.

Petrol rated 95 RON has the same resistance to knock in this test as a mixture of 95% iso-octane and 5% n-heptane by volume. Petrol rated 98 RON is compared with a 98% iso-octane reference mixture. These are comparisons of behaviour, not descriptions of the actual fuel's composition. Fuels can even have ratings above 100.

North American pumps usually display the **Anti-Knock Index (AKI)**, the average of the Research and Motor Octane Numbers. The two tests use different operating conditions, so a North American pump's number cannot be compared directly with RON.

<span class="sources">[US Energy Information Administration: octane in depth](https://www.eia.gov/energyexplained/gasoline/octane-in-depth.php)</span>

</details>

<details><summary>Is premium petrol worth buying?</summary>

For an engine designed to run on 95 RON, switching to 98 does not change its compression ratio. If it can already operate at its most efficient ignition timing on 95, there may be no benefit.

High-performance petrol engines are more likely to require or recommend higher-octane fuel. For example, the 2024 Volkswagen Golf R specification for New Zealand lists 98 RON as the minimum, not merely a recommendation.

| Manufacturer's fuel specification | Using 95 RON |
|---|---|
| 95 minimum | Normal operation; 98 may offer no benefit. |
| 98 recommended, 95 permitted | May reduce maximum power or efficiency, but is within the engine's intended operating conditions. |
| 98 minimum | Not approved; the engine's knock protection may be insufficient to prevent damage. |

The minimum and recommended grades depend on the particular engine and market. They are given in the vehicle handbook or near the fuel filler.

<span class="sources">[AAA: premium fuel study](https://www.ace.aaa.com/content/ace-www/en/automotive/advocacy/premium-fuel-study.html) · [Volkswagen NZ: Golf R MY2024 specification](https://www.volkswagen.co.nz/idhub/content/dam/onehub_pkw/importers/nz/pv/spec-sheets/march-2024/Golf%20R%20MY24%20Spec%20Sheet%20-%2010%20Apr.pdf#page=1)</span>

</details>

<details><summary>How does the engine adapt to different petrol grades?</summary>

Most cars do not measure octane directly. A **knock sensor** attached to the engine detects vibrations characteristic of knock. If knock occurs, the engine control unit (ECU) can delay the spark so that less of the mixture burns while the piston is still compressing it. This reduces the risk of knock, but can also reduce power and efficiency. The ECU can gradually advance the spark again when conditions permit. Some turbocharged engines also adjust boost pressure.

The ECU does not have to rediscover the knock limit every time the driver accelerates. With **adaptive knock control**, it can remember timing corrections for different engine speeds and loads and use them before knock occurs again.

Sensors can detect very mild knock, even when the driver hears nothing. Engines designed to operate near the knock limit can tolerate occasional mild events, but strong or sustained knock can cause damage. If 95 RON is permitted by the manufacturer, the control system is intended to accommodate it. Knock control does not make fuel below the required minimum safe.

<span class="sources">[Bosch: knock sensor](https://www.bosch-mobility.com/en/solutions/sensors/knock-sensor/) · [Automotive Control Systems: control of spark timing](https://www.cambridge.org/core/books/abs/automotive-control-systems/control-of-spark-timing/FADD5B3A950850B1B0ED2FA3F0B9ACE5) · [Bosch ME-Motronic: adaptive knock control](https://manualzz.com/doc/31845973/bosch-me-motronic-engine-management-technical-instruction)</span>

</details>

### Diesel grades and cetane

In a diesel engine, spontaneous ignition is intentional. Rather than resisting self-ignition, the fuel needs to ignite reliably soon after it is injected into the hot air.

The **cetane number** measures diesel's ignition quality in a standardised test. A higher number generally means a shorter delay between injection and ignition, which can help the engine start and run smoothly. Like octane, cetane is not a measure of the fuel's energy content.

Diesel grades also differ in how well they flow in cold weather.

<details><summary>Why is there a winter grade of diesel?</summary>

As diesel cools, some of its hydrocarbons form wax crystals. These can accumulate on the fuel filter and block the fuel supply even though most of the fuel in the tank is still liquid.

Winter diesel is blended for colder temperatures. Additives can also change the way the wax crystals grow, helping the fuel pass through the filter. A tank filled in a warm region may therefore cause problems when a truck travels into a much colder one.

<span class="sources">[Infineum: diesel winter operability](https://www.infineuminsight.com/en-gb/articles/winter-operability/)</span>

</details>

### Alternative fuels

Petrol and diesel are not the only fuels that can power a combustion engine. Some alternatives can be mixed with conventional fuel; others require different fuel storage, injection equipment or engine designs.

**Biofuels** are made from biological material rather than fossil crude oil. Ethanol can be mixed with petrol, and biodiesel can be mixed with conventional diesel. The permitted blend depends on the vehicle.

<details><summary>What do E5, E10, E85, B7 and HVO mean?</summary>

| Label | Meaning |
|---|---|
| E5 / E10 | Petrol containing up to 5% / 10% ethanol by volume. |
| E85 | A high-ethanol petrol blend for compatible flex-fuel vehicles. Its ethanol content can vary with the season. |
| B7 / B20 | Diesel blended with up to 7% / nominally 20% biodiesel (FAME), made by chemically processing oils or fats. |
| HVO | Hydrotreated vegetable oil, a renewable diesel made by converting oils or fats into hydrocarbons. It is chemically closer to conventional diesel than FAME and can be used in many diesel engines when approved by the manufacturer. |

Ethanol has a high octane rating but contains less energy per litre than petrol. A vehicle running on a high-ethanol blend may therefore need more litres to travel the same distance. The ethanol content and octane rating are separate properties: a petrol pump can be labelled both E10 and 95 RON.

<span class="sources">[US Department of Energy: fuel blends](https://afdc.energy.gov/fuels/blends) · [Fuel properties](https://afdc.energy.gov/fuels/properties) · [Renewable diesel](https://afdc.energy.gov/fuels/renewable-diesel)</span>

</details>

Other fuels change how energy is stored on the vehicle:

- **LPG (liquefied petroleum gas):** mainly propane and butane, stored as a liquid under pressure. Some cars can switch between petrol and LPG.
- **CNG (compressed natural gas):** mainly methane, stored as a gas under high pressure and used in some cars, buses and trucks.
- **Hydrogen:** can be burned in a specially designed combustion engine, or used in a fuel cell to generate electricity for an [electric motor](electric-and-hybrid.md#electric-vehicles). Both approaches need specialised hydrogen storage.

It is also possible to manufacture **synthetic fuels** with properties similar to conventional petrol or diesel. For example, some e-fuels are made by combining hydrogen and captured carbon dioxide using energy. They can be designed to suit existing engines; burning them still releases carbon dioxide, and their overall environmental impact depends on how they are produced.

<span class="sources">[US Department of Energy: alternative fuels](https://afdc.energy.gov/fuels) · [Fuel properties](https://afdc.energy.gov/fuels/properties)</span>

## How much is burned

A litre of petrol contains about 31 million joules of chemical energy. Only some of that energy reaches the wheels. Hot exhaust and the cooling system carry away much of the rest; friction and equipment driven by the engine also consume power.

![Illustrative energy split for a conventional petrol car in mixed driving: roughly 70 per cent engine losses, 10 per cent drivetrain and accessories, and 20 per cent reaching the wheels.](img/fuel-energy-split.svg)

These proportions vary with the engine and driving conditions. At idle, none of the fuel's energy moves the vehicle. On a motorway, the wheels generally receive a larger share.

<span class="sources">[US Department of Energy: where the energy goes](https://www.fueleconomy.gov/feg/atv.shtml)</span>

### Idling and driving

The engine needs fuel even when the car is stationary. Its pistons, bearings and pumps must keep moving, and a petrol engine must draw air past its partly closed throttle. Combustion releases much more energy than is needed for that mechanical work; much of the energy leaves as heat. The fuel does not all go into overcoming friction.

Consider a car which burns 0.8 L/h at idle and uses 6 L/100 km at a steady 100 km/h:

| Situation | Fuel per hour | Fuel in 10 minutes |
| --- | ---: | ---: |
| Idling | 0.8 L | 0.13 L |
| Driving at 100 km/h | 6 L | 1 L |

This example is illustrative, not a measurement of a particular car. Idling requires much less fuel per hour, but it gets the car nowhere. Engine size, temperature and accessories such as air conditioning affect both figures. The US Department of Energy gives approximately 0.95–1.9 L/h as a broad idling estimate; small warm engines with little accessory load can use less.

<span class="sources">[US Department of Energy: driving more efficiently](https://www.fueleconomy.gov/feg/driveHabits.jsp)</span>

### Slowing down without burning fuel

**A moving car can keep its engine turning without burning any fuel.**

When you release the accelerator in gear, the direction of power transmission can reverse. Instead of the engine turning the wheels, the moving wheels turn the engine through the gearbox. In many modern injection engines, the computer stops injecting fuel entirely while the wheels keep the engine sufficiently above idle speed. This is called **deceleration fuel cut-off**.

Shift to neutral, and the connection to the wheels is lost. The engine must now burn fuel to keep itself turning at idle. This is why shifting to neutral on a descent where you need to slow down can actually increase fuel consumption, as well as removing [engine braking](engine.md#engine-braking).

Fuel injection resumes before the engine falls to idle; cold engines and other operating conditions can also prevent fuel cut-off. Coasting in gear slows the car more quickly than coasting with the engine disconnected. If you need to maintain momentum rather than slow down, the overall fuel use depends on the whole journey, not just whether the instantaneous reading is zero. Some automatic cars manage a separate sailing mode themselves. Do not select neutral to coast downhill: keeping the vehicle under control comes first.

<span class="sources">[Mitsubishi service information on deceleration fuel shut-off](https://mitsubishitechinfo.com/data/DG/2022/02/HTML/N502040A10002600USA.htm) · [Highway Code, rule 122 on coasting](https://www.gov.uk/guidance/the-highway-code/general-rules-techniques-and-advice-for-all-drivers-and-riders-103-to-158)</span>

### Waiting at a red light

When the vehicle is stationary, its wheels can no longer keep the engine turning. Fuel cut-off during a descent and fuel use while waiting at a light are therefore two different situations.

- **Manual:** for an ordinary wait, select neutral, release the clutch pedal and hold the car with the brake. Leaving a gear selected with the clutch fully pressed also disconnects the engine, but keeps the clutch release mechanism loaded. For a very brief stop, remaining ready to move off can be appropriate.
- **Conventional automatic:** in D, a [torque converter](coupling.md#the-torque-converter) may still transmit a small torque to the stationary wheels. The brakes prevent movement, but the engine has to keep circulating oil in the converter. N usually removes some of that load. For a normal short stop, leaving the selector in D and holding the brake is the intended operation of many automatics. Repeatedly selecting N is not necessary. For a longer wait, follow the vehicle's handbook and secure the vehicle.
- **Stop-start systems:** many cars switch the engine off automatically at a stop and restart when the driver is ready to move. Depending on the design, selecting N or releasing the brake changes this behaviour. Some dual-clutch and automatic transmissions also disconnect the drive internally while stopped.

See [Holding still](holding.md#temporary-stops) for the ways the brakes keep the vehicle stationary.

<span class="sources">[Toyota: stopping and parking](https://www.toyota.com/content/dam/toyotaowners/digital-owners-manual-v2/en/om0e310u/chapter/ch04se010401.html) · [Toyota: stop-start operation](https://www.toyota.com/content/dam/toyotaowners/digital-owners-manual-v2/en/om35c07u/chapter/ch04se050412.html)</span>

### Litres per hour and litres per 100 km

Fuel consumption can be displayed in two ways:

- **L/h** measures how quickly fuel is leaving the tank right now. It works at any speed, including when the vehicle is stopped. It is particularly useful on tractors, which may spend hours operating machinery without travelling far.
- **L/100 km** measures how much fuel is used to cover a given distance. It is useful for comparing road journeys.

At 10 km/h, it takes ten hours to cover 100 km. At 50 km/h, it takes only two. Even if the faster car uses more fuel each hour, it may use less fuel to finish the trip. At zero speed, litres per 100 km has no finite meaning.

The graph below shows the modelled hourly fuel consumption of Carlito's saloon on level ground, at a steady speed in the gear selected by the existing fuel widget. Its idle point is shown separately: the engine idles in neutral.

![Fuel consumption in litres per hour versus steady road speed on level ground in the Carlito saloon model. The line rises from low road speeds to about 5.7 L/h at 100 km/h and rises faster at higher speeds. A separate dot at zero indicates neutral idle.](img/fuel-rate-speed.svg)

At low speeds, the engine's own losses continue for the entire journey, and low gears can keep the engine spinning relatively fast. At high speeds, the car needs much more power to push air out of its way: doubling the speed roughly quadruples the air resistance and requires about eight times the aerodynamic power. See [Air and rolling resistance](resistance.md).

These effects explain why the curve in litres per 100 km has a minimum even though the car generally burns more fuel each hour as it goes faster. Real engines also change their efficiency with RPM and load, and transmission ratios differ, so there is no single most economical speed for every car.

### Gears, hills and loads

At a given road speed, a higher gear lets the engine turn more slowly while supplying the same power to the wheels. This can reduce engine friction and pumping losses. A gear can also be too high: the engine may shake or be unable to supply the torque required, and a lower gear is then necessary.

A climb adds the work of lifting the vehicle. A heavier vehicle takes more energy to climb or accelerate and usually has more rolling resistance, but extra mass by itself does not increase aerodynamic drag. A headwind or roof box changes the work needed to push through the air. Going downhill, gravity supplies some of the required power and can eventually drive the engine instead.

Try changing the speed, slope and gear below. Compare the hourly fuel rate in the readout with the fuel per 100 km on the graph. At 0 km/h, note how the engine still uses fuel.

<div class="widget" data-widget="fuel-burn"></div>

<div class="widget-limits" hidden>

The car is Carlito's `sedan`, at steady speed with no wind. The curve selects the highest feasible gear that keeps the engine above 1,200 rpm where possible; the marker uses the selected gear. Gear changes explain the steps in the curve. The separate hourly graph uses the same steady-state calculation on level ground. Neither graph is a measured fuel economy map.

The model uses a constant indicated petrol efficiency of 0.41. Its other losses vary with RPM and road load; a real engine's indicated efficiency also varies. At a standstill it assumes neutral idle. On a steep enough descent, braking absorbs power beyond the engine's own losses. Air conditioning and most electrical loads are not included.

</div>

## What Carlito simulates

| Reading | How it is obtained |
| --- | --- |
| Fuel rate | Calculated from engine speed and the fuel actually delivered by the drivetrain controller, using the model's fuel energy and indicated efficiency. |
| Tank level | Fuel consumption reduces the amount remaining in a deliberately scaled-down tank. |

<details><summary>Model parameters and limitations</summary>

The indicated efficiency is fixed at 0.41 for petrol and 0.45 for diesel. The tank holds 500 seconds' worth of fuel at rated full power, so the gauge moves visibly in a short session. An empty tank does not stop the engine. See [simulation parameters](simulation.md#fuel-coolant-battery-and-air).

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `fuel` | out | % | Remaining fuel; warning below 15 %. |
| `fuel_rate` | out | L/h | Modelled instantaneous fuel consumption. |

## Related

- [The engine](engine.md)
- [Air and rolling resistance](resistance.md)
- [Engine cooling](cooling.md)
- [Electrical supply and instruments](auxiliary.md)
