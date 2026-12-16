[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Engine cooling

<p class="lead">This page explains engine temperature regulation and cabin heating and cooling.</p>

<div class="badges" role="group" aria-label="Vehicle families">
<span class="badge yes" title="Combustion-engine cars and vans">Car</span>
<span class="badge yes" title="Diesel trucks">Truck</span>
<span class="badge yes" title="Diesel tractors">Tractor</span>
</div>

## The radiator and the coolant

As explained in [Fuel](fuel.md#how-much-is-burned), an engine converts only part of the fuel's energy into mechanical work. Some of the remaining energy leaves through the exhaust, and some heats the engine itself. The cooling system removes this heat while keeping the engine at a suitable operating temperature.

When fuel burns inside a cylinder, heat passes from the hot gases into the surrounding metal. Without cooling, the metal and lubricating oil would eventually become too hot to function properly.

In a liquid-cooled engine, passages in the engine block and cylinder head surround the cylinders. Together they form the **water jacket**. A pump circulates a liquid called **coolant** through these passages, carrying heat away from the engine.

The coolant then passes through the **radiator**, usually located at the front of the vehicle. Instead of flowing through one large pipe, it travels through many narrow tubes. Thin metal fins attached to the tubes greatly increase the surface area exposed to the air.

Heat travels through the metal by conduction and is transferred to the passing air by convection. Increasing the airflow allows more heat to be carried away. These are applications of the principles explained in [Heat transfer](mechanical-basics.md#heat-transfer).

The cooled liquid returns to the engine and the cycle repeats.

![Coolant circulates from the pump through the engine water jacket. The thermostat controls the radiator and bypass paths. The heater core provides a separate path back to the pump, and the expansion tank connects to the return side. A fan draws air through the radiator.](img/cooling-circuit.svg)

![A radiator cutaway shows coolant flowing down through parallel tubes connected by folded metal fins. An enlarged cross-section shows heat passing from the coolant through the metal and into air flowing between the fins.](img/radiator-cutaway.svg)

<span class="sources">[MAHLE: engine cooling and air conditioning](https://www.mahle-aftermarket.com/na/en/products-and-services/engine-cooling-%26-air-conditioning/)</span>

<span id="the-thermostat"></span>

## Controlling engine temperature

A car's engine speed and power can change considerably during a journey, yet its coolant temperature gauge usually remains close to the same position once the engine is warm. Many engines operate with coolant near 90 °C, although the exact temperature varies.

The aim is not to cool the engine as much as possible, but to remove heat at roughly the same rate as it enters the cooling system.

<span id="why-a-cold-engine-is-less-efficient"></span>
<details id="why-engines-need-to-warm-up"><summary>Why engines have an optimum operating temperature</summary>

Several physical properties change with temperature:

- **Thermal expansion:** metal components expand as they warm up. Engineers choose their dimensions so that the clearances between moving parts are appropriate at operating temperature.
- **Lubrication:** cold oil is thicker and creates more resistance to movement. Immediately after starting, oil may also take a little time to reach some parts of the engine. Excessively hot oil can become too thin to maintain an effective lubricating film.
- **Combustion:** fuel evaporates less readily on cold surfaces, particularly in petrol engines. The engine computer may inject extra fuel to compensate and adjust combustion to warm the catalytic converter quickly.
- **Heat transfer:** colder cylinder walls absorb more heat from the combustion gases, leaving less energy available for mechanical work.
- **Material resistance:** excessive temperatures can weaken or distort metal components and damage seals and gaskets.

The optimum operating temperature is therefore a compromise between efficiency, lubrication and mechanical durability. The coolant temperature gauge does not tell the whole story: the oil can take longer to warm up than the coolant.

<span class="sources">[US Department of Energy: fuel economy in cold weather](https://fueleconomy.gov/FEG/coldweather.shtml)</span>

</details>

### The thermostat

When the engine is cold, the **thermostat** restricts the flow of coolant to the radiator. In a common design, coolant circulates through the engine and a shorter passage called a bypass instead. This allows the engine to warm up quickly.

As the coolant warms, the thermostat gradually opens the route to the radiator. More heat can escape. If the coolant cools again, the valve moves towards its closed position.

A common thermostat achieves this without a computer or an electric motor. It contains a sealed capsule of wax. Wax expands considerably when it changes from a solid to a liquid, and contracts again when it solidifies. Different wax formulations melt at different temperatures, allowing engineers to select the temperature at which the thermostat begins to open.

As the wax expands, it pushes a piston, opening the valve against a spring. When the wax cools and contracts, the spring closes the valve again. Some modern engines use electronically controlled valves or electrically heated thermostats to adjust their operating temperature.

![A simplified double-valve wax thermostat in two positions. When cold, the main valve closes the radiator path and leaves the bypass open. As the wax expands, the capsule moves against the spring, opening the main valve and closing the bypass.](img/wax-thermostat.svg)

### The fan

The radiator needs a continuous flow of air to carry heat away from the coolant. At motorway speeds, the vehicle's movement usually provides sufficient airflow. A cooling fan provides additional airflow when travelling slowly or standing still, but it may also be needed at motorway speeds, for example when a heavily loaded truck climbs a long hill or when the outside temperature is particularly high.

Passenger cars commonly use electric fans, while trucks and tractors often use large engine-driven fans with controllable couplings.

The amount of heat an engine produces depends on its load, but the airflow created by the vehicle's movement depends largely on its speed. These two things do not always increase together.

| Operating conditions | Heat entering the cooling system | Airflow from vehicle movement |
| --- | --- | --- |
| Car waiting at a traffic light | Relatively little | Almost none |
| Car cruising on a motorway | Moderate | High |
| Truck climbing a steep hill slowly | High | Limited |
| Tractor ploughing a field | High | Very limited |

This is why a tractor travelling at walking speed can need a much more powerful cooling fan than a car travelling at motorway speed.

Heat can also enter the cooling system from equipment other than the engine. A truck with a [hydraulic retarder](brakes.md#the-retarder) that transfers heat to the engine coolant can place considerable demands on the radiator during a descent, even when fuel injection is cut off.

<details><summary>How air flows through the engine compartment</summary>

The grille at the front of a car allows outside air to enter the engine compartment. Behind it, several components may need this airflow:

- The **radiator**, which removes heat from the engine coolant.
- The [**condenser**](#air-conditioning), which releases heat collected from the cabin by the air-conditioning system.
- The [**intercooler**](engine.md#other-parts-in-and-around-the-engine), found on many turbocharged engines, which cools the compressed air before it enters the engine.

These components are all *heat exchangers*: they transfer heat from one fluid to another without mixing them. They are often mounted one behind another, so the same outside air passes through several of them. The exact arrangement varies between vehicles.

![Simplified example of a car with three heat exchangers mounted behind the grille. Some oncoming air passes around the car; some passes through the heat exchangers and fan before leaving underneath the engine compartment.](img/engine-compartment-airflow.svg)

Each contains numerous narrow air passages. Although these passages provide a large surface area for heat transfer, they also make it harder for air to pass through. Much of the oncoming air therefore takes an easier path around the vehicle.

The cooling fan draws additional air through the heat exchangers. This is why it can improve cooling even when the vehicle is travelling at motorway speeds.

</details>

<details><summary>How much power does a cooling fan need?</summary>

While a passenger car's electric radiator fan typically consumes 150–800 W, a heavy truck's mechanically driven cooling fan can require up to 50 kW under demanding conditions. That is comparable to the entire engine output of a small city car.

This explains why trucks use controllable fan couplings: driving the fan continuously at full speed would consume a considerable amount of fuel.

</details>

<span class="sources">[MAHLE: how a wax thermostat works](https://techtool.mahle.com/us/pkw/components/ec03_thermo) · [Snap-on: modern cooling system design](https://www.snapon.com/EN/UK/Diagnostics/News-Centre/technical-focus/modern-cooling-system-design-and-diagnostics)</span>

<span id="why-coolant-does-not-boil-at-100-c"></span>
<span id="why-coolant-does-not-boil-at-100-°c"></span>

## Antifreeze and pressurisation

Water is effective at carrying heat, but it freezes at 0 °C and boils at 100 °C at ordinary atmospheric pressure. Neither is desirable inside an engine. Freezing water expands and can break metal components. Boiling can create pockets of vapour that separate liquid coolant from hot metal, making cooling less effective.

Engine coolant usually consists of water mixed with **antifreeze**, which lowers its freezing temperature and raises its boiling temperature. Coolant also contains corrosion inhibitors, which protect metal surfaces by forming thin protective layers or controlling the acidity of the liquid. These additives gradually lose their effectiveness, which is one reason coolant needs periodic replacement.

The system raises the boiling temperature further by operating under pressure. Just as water can reach a higher temperature in a pressure cooker before boiling, coolant can remain liquid above 100 °C in a sealed cooling system. A pressure cap limits the pressure, while an expansion tank provides space for the coolant to expand as it warms.

A 50/50 mixture of water and ethylene glycol freezes at about −37 °C and boils at about 108 °C at atmospheric pressure. Pressurising it to 1 bar above atmospheric pressure raises its boiling point to around 129 °C.

If the system loses pressure, the same coolant can boil at a lower temperature. This is also why removing the cap of a hot cooling system can cause coolant to boil suddenly and escape.

<span class="sources">[Mobil: coolant freeze and boiling protection](https://www.mobil.com/en/mx/passenger-vehicle-lube/pds/as-xx-mobil-coolant-conventional-series)</span>

<span id="very-cold-and-very-hot-weather"></span>

## Extreme temperatures

Even ordinary passenger cars sold in Western Europe are designed for a wide range of climates. Manufacturers test vehicles at temperatures as low as −30 °C and as high as +50 °C, although these test temperatures are not necessarily guaranteed operating limits.

As explained in [Heat transfer](mechanical-basics.md#heat-transfer), the greater the temperature difference, the faster heat can be transferred under otherwise identical conditions.

With coolant at 90 °C, the temperature difference is 70 °C on a 20 °C day but only 40 °C on a 50 °C day. The radiator can still cool the engine in a desert, but it has less cooling capacity under otherwise identical conditions.

Once the thermostat is fully open and the fan is running at maximum speed, the system has little remaining capacity to increase cooling. If heat enters the coolant faster than the radiator can remove it, the engine temperature continues to rise. Oil becomes thinner, metal parts can distort, and the gasket sealing the cylinder head to the block can fail. Some modern engines limit their power to reduce heat production before serious damage occurs.

Cold weather presents a different problem. A running engine produces its own heat, and the thermostat can restrict radiator flow to retain it. But a vehicle parked overnight eventually approaches the outside temperature. In parts of Siberia, temperatures below −60 °C have been recorded, cold enough to exceed the protection offered by ordinary coolant mixtures. If the coolant begins to freeze, ice crystals can block narrow passages, preventing coolant circulation and causing the engine to overheat even in extremely cold weather. Expanding ice can also crack the engine block or radiator. Older vehicles filled with plain water were particularly vulnerable.

Vehicles used in cold regions may have coolant and lubricants selected for lower temperatures. In countries such as Canada, Sweden and Finland, vehicles can also be equipped with an **engine preheater**, which warms the engine block or coolant before starting.

Some engine preheaters are powered by electricity from an external socket while the vehicle is parked. Others are self-contained units, typically installed under the bonnet, that burn a small amount of fuel to heat the coolant without starting the engine.

Preheating makes starting easier, reduces cold-start wear and allows cabin heating to become available sooner. Although not normally essential, it can make the difference between a successful and unsuccessful start in exceptionally cold weather.

<span class="sources">[WMO: Asian cold-temperature record](https://wmo.int/asu-map?map=Temp_014) · [WMO: high-temperature records](https://wmo.int/media/news/wmo-verifies-3rd-and-4th-hottest-temperature-recorded-earth) · [MAHLE: cooling-system maintenance](https://workshop-heroes.mahle.com/en/article/maintenance-cooling-circuit)</span>

<span id="heating-and-cooling-the-cabin"></span>

## Cabin heating

A combustion engine produces heat that would otherwise be released into the outside air. Some of this heat can instead be used to warm the cabin.

Hot coolant passes through a small radiator inside the dashboard called the **heater core**. A blower pushes cabin air through its fins, warming the air before it reaches the passengers. This explains why a conventional car's heater often blows cold air for the first few minutes after starting.

<details><summary>The economics of cabin heating in winter</summary>

In a conventional car with a warm combustion engine, heating the cabin costs almost nothing in additional fuel. The heat would otherwise be released through the radiator, and the blower requires only a relatively small amount of additional electricity (see [Electrical supply and instruments](auxiliary.md#what-uses-the-electricity)).

Using the heater while the engine is cold can slow its warm-up. Some efficient diesel engines also produce so little waste heat at low loads that the cabin heater needs help from a supplementary electric or fuel-fired heater, which consumes additional energy. In a hybrid vehicle, heating demand may require the combustion engine to keep running when it could otherwise switch off.

Turning the cabin heater to maximum can even help remove heat from an overheating engine, since the heater core effectively acts as an additional radiator.

</details>

## Air conditioning

Vehicle air conditioning uses the [refrigeration circuit](mechanical-basics.md#the-refrigeration-circuit) to move heat from the cabin to the outside air, even when the outside air is hotter than the cabin.

The evaporator is usually located inside the dashboard. The blower pushes air through its cold fins, cooling the air before it enters the cabin. Depending on the ventilation settings, this air comes from outside or is recirculated from inside the cabin. The condenser is usually mounted near the engine radiator, where outside air carries the heat away. The cooling fan can help cool the condenser even when the vehicle is stationary.

<details><summary>Why is the condenser mounted next to the radiator?</summary>

Although the engine compartment can become very hot, the condenser is usually mounted in front of the engine radiator, where it receives relatively cool outside air.

This arrangement allows the two systems to share the same air intake and cooling fan, saving space, weight and cost. See [The fan](#the-fan) for an illustration of how air passes through the heat exchangers.

There is a trade-off: the condenser warms the air before it reaches the engine radiator, reducing its cooling capacity. Engineers must account for this additional heat when sizing the radiator and fan, particularly for vehicles operating in hot climates.

</details>

In many combustion-engine vehicles, the compressor is driven by a belt connected to the engine. Electric and many hybrid vehicles use an electrically driven compressor, allowing the air conditioning to work without a running combustion engine.

Unlike conventional cabin heating with a warm combustion engine, air conditioning requires additional power to drive the compressor. This increases fuel consumption in combustion-engine vehicles and reduces the driving range of electric vehicles.

Air conditioning also removes moisture from the air. Water vapour condenses on the cold evaporator and drains outside the vehicle. This is why a puddle of water can appear underneath a parked car after the air conditioning has been running.

In winter, moisture from passengers' breath, wet clothing and shoes can condense on the cold windows, causing them to mist up. Many vehicles automatically switch on the air conditioning when the windscreen demisting mode is selected. The air conditioner is still working in cooling mode: air first passes through the cold evaporator, where some of its moisture condenses and drains away, before passing through the heater core. The resulting warm, dry air helps evaporate the moisture on the windows. The air conditioning is therefore useful even when the driver wants to heat rather than cool the cabin.

![In windscreen demisting mode, air first passes through the cold evaporator, where moisture condenses and drains away. The air then passes through the heater core and reaches the windscreen as warm, dry air.](img/demisting-airflow.svg)

## Heat pumps

Unlike a combustion-engine car, an [electric vehicle](electric-and-hybrid.md#electric-vehicles) does not have a large, continuously hot engine from which to recover heat. Its cabin heating may therefore rely on an electric resistance heater or a [heat pump](mechanical-basics.md#heating-with-a-heat-pump).

A heat pump can deliver the same amount of cabin heat while consuming considerably less battery energy than a resistance heater. Some vehicles use heat from outside air, while others can also recover heat from components such as the electric motor or battery.

As the outside temperature falls, heat pumps generally become less efficient, and their available heating capacity can decrease. Some vehicles supplement their heat pump with resistance heating in severe cold. Heating the cabin can therefore have a considerable effect on an electric vehicle's driving range, particularly in winter.

<span class="sources">[MAHLE: cabin heat exchangers](https://www.mahle-aftermarket.com/na/en/products-and-services/engine-cooling-%26-air-conditioning/) · [US Department of Energy: heat pumps in electric vehicles](https://www.energy.gov/articles/winterizing-your-electric-vehicle)</span>

## What Carlito simulates

| Reading | How it is obtained |
| --- | --- |
| Coolant temperature | A simplified model based on fuel consumption, rather than accelerator position. |

<details><summary>Model parameters and limitations</summary>

The temperature starts at 20 °C and moves at 2 °C per second towards a target of 90 °C at zero fuel consumption or 108 °C at rated full fuel consumption. The target varies between them with fuel rate. Switching off moves the target back to 20 °C. The ordinary model does not reach the 110 °C warning threshold. There is no simulated coolant flow, thermostat, radiator, fan, ambient temperature effect, cabin heating or engine damage. See [simulation parameters](simulation.md#coolant).

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `coolant` | out | °C | Modelled coolant temperature; warning threshold 110 °C. |

## Related

- [The engine](engine.md#other-parts-in-and-around-the-engine)
- [Fuel](fuel.md)
- [Electrical supply and instruments](auxiliary.md)
