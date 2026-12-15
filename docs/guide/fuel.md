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

<figure>
<img src="img/dashboard-fuel-temperature-gauges.jpg" alt="Honda instrument panel with fuel level gauge marked E and F and coolant temperature gauge marked C and H, next to the speedometer">
<figcaption>Fuel and coolant temperature gauges. Photo: OKJaguar, CC BY-SA 4.0, <a href="https://commons.wikimedia.org/wiki/File:Honda_Pilot_dashboard.jpg">Wikimedia Commons</a>.</figcaption>
</figure>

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

Petrol and diesel are mixtures of hydrocarbons, traditionally obtained by refining crude oil. The two fuels suit different ways of starting combustion.

| | Petrol | Diesel |
|---|---|---|
| Ignition | A spark ignites the mixture of air and fuel. | Fuel is injected into air made hot by compression and ignites without a spark. |
| Volatility | Evaporates relatively easily. | Evaporates less readily. |
| Chemical energy per litre | About 31–32 MJ | About 36 MJ |
| Typical vehicles | Passenger cars, small vans | Heavy trucks, tractors, some cars and vans |

Diesel contains more energy per litre, but fuel consumption also depends on how efficiently the engine converts that energy into work.

### Petrol grades and octane

The numbers 95 and 98 on many European petrol pumps are **Research Octane Numbers (RON)**. In North America, pumps generally show a different rating, the Anti-Knock Index (AKI), which averages two octane tests. The numbers on the two scales cannot be compared directly.

In a petrol engine, the spark starts a flame which spreads through the compressed air–fuel mixture. As the flame advances, it raises the pressure and temperature of the mixture that has not yet burned. If this remaining mixture ignites by itself too early, it creates sharp pressure waves inside the cylinder. This is called **knock**. Severe or prolonged knock can damage the engine.

A higher octane rating means the fuel resists this unwanted self-ignition better. It allows an engine designed for it to use higher compression, more turbocharger boost or earlier ignition timing. It does not mean the fuel contains more energy.

<span class="sources">[US Energy Information Administration: octane in depth](https://www.eia.gov/energyexplained/gasoline/octane-in-depth.php)</span>

<details><summary>Is premium petrol worth buying?</summary>

An engine designed for 95 RON petrol will not necessarily produce more power or use less fuel on 98 RON. It can only benefit if its design and control system can make use of the extra resistance to knock.

Many modern engines have knock sensors that detect the characteristic vibrations. If knock occurs, the computer can delay the spark to reduce the risk, at the cost of some performance or efficiency.

When the manufacturer requires a higher octane grade, use that grade or higher. When it merely recommends premium petrol but permits regular petrol, the possible benefit depends on the engine and driving conditions.

<span class="sources">[AAA: premium fuel research](https://gasprices.aaa.com/premium-fuel-research/)</span>

</details>

### Diesel grades and cetane

In a diesel engine, self-ignition is intentional. The **cetane number** describes how readily diesel fuel ignites under standard test conditions. A higher cetane number generally means a shorter delay between injection and ignition, which can help the engine start and run smoothly. It is not a measure of energy content.

Diesel grades also differ in how well they flow at low temperatures.

<details><summary>Why is there a winter grade of diesel?</summary>

Some of the hydrocarbons in diesel form wax crystals as the fuel cools. The crystals can block the fuel filter before the whole tank appears solid, starving the engine of fuel.

Winter diesel is blended for colder conditions, sometimes with additives that alter the size and shape of the wax crystals so that fuel can still pass through the filter. The grade needed depends on the climate. Fuel bought in a warm region may not be suitable when driving into a much colder one.

<span class="sources">[Ampol: winter diesel](https://www.ampol.com.au/your-vehicle/petrols-and-diesels/winter-diesels)</span>

</details>

<details><summary>What happens if you use the wrong fuel?</summary>

**Petrol in a diesel engine.** Diesel fuel also lubricates moving parts inside the high-pressure injection pump and injectors. Petrol has poorer lubricating properties, so mixing it with diesel can cause excessive wear or even pump failure.

**Diesel in a petrol engine.** Diesel does not evaporate as readily as petrol, making it difficult to form the air–fuel mixture needed for spark ignition. The engine may [misfire](glossary.md#misfire), produce smoke or fail to start. Unburned fuel can also damage the catalytic converter.

Diesel filling nozzles are generally wider than petrol nozzles, making it difficult to put diesel into many petrol cars. The reverse mistake is easier.

In either case, the driver should not start the engine and should arrange to have the tank drained.

</details>

### Alternative fuels

Not all engine fuels come directly from crude oil. Some can be blended with conventional fuel, while others require a different fuel system or a specially designed engine.

| Fuel | What makes it different |
|---|---|
| Ethanol blends | Ethanol is an alcohol that can be produced by fermenting plant material. E5 and E10 contain up to 5% and 10% ethanol by volume. E85 is a much higher-ethanol blend intended for compatible flex-fuel vehicles; its actual composition can vary with the season. Ethanol has a high octane rating but contains less energy per litre than petrol. |
| Biodiesel (FAME) | Made by chemically processing oils and fats, including used cooking oil. B7 contains up to 7% biodiesel; B20 contains about 20%. Higher blends require suitable engines and fuel systems. |
| Renewable diesel (HVO) | Also made from oils and fats, but hydrogen is used to turn them into hydrocarbons similar to those in conventional diesel. Unlike FAME, it can often replace diesel without modifications if the vehicle manufacturer approves the fuel. |
| LPG (liquefied petroleum gas) | Mainly propane and butane, stored as a liquid under pressure. It can power a spark-ignition engine with suitable fuel storage and delivery equipment. Some cars can switch between LPG and petrol. |
| CNG (compressed natural gas) | Mainly methane, stored as a gas at high pressure. It requires strong tanks and appropriate fuel metering equipment. It is used in some cars, buses and trucks. |

The octane rating and ethanol content of petrol are separate properties. For example, a pump may be labelled both 95 RON and E10. Always check which fuels and blends the vehicle is designed to accept.

<span class="sources">[US Department of Energy: fuel properties](https://afdc.energy.gov/fuels/properties) · [Fuel blends](https://afdc.energy.gov/fuels/blends) · [Biodiesel](https://afdc.energy.gov/fuels/biodiesel-basics) · [Renewable diesel](https://afdc.energy.gov/fuels/renewable-diesel)</span>

**Synthetic fuels** are manufactured from other substances rather than simply separated from crude oil. One approach combines hydrogen with captured carbon dioxide to make hydrocarbons; the resulting e-fuel can be formulated to meet an existing petrol or diesel specification. Producing it requires energy, and burning it still releases carbon dioxide. Its overall environmental impact depends on how it is made.

**Hydrogen** can also be burned in an engine designed for it, or supplied to a fuel cell that generates electricity for an [electric motor](electric-and-hybrid.md#electric-vehicles). The latter is an electric vehicle carrying its energy in hydrogen rather than relying solely on a large battery. Both approaches require specialised hydrogen storage.

<span class="sources">[US Department of Energy: alternative fuels](https://afdc.energy.gov/fuels) · [International Energy Agency: low-emissions fuels](https://www.iea.org/reports/global-hydrogen-review-2026/executive-summary)</span>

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
