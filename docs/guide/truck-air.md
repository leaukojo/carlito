# Compressed-air supply

<p class="lead">This page explains how trucks produce, store and distribute compressed air.</p>

<div class="badges" role="group" aria-label="Vehicle families in Carlito">
<span class="badge no">Car</span>
<span class="badge yes">Truck</span>
<span class="badge no">Tractor</span>
</div>

## What compressed air is used for

Just as a vehicle can use electricity to power electrical equipment and pressurised oil to operate [hydraulic equipment](mechanical-basics.md#hydraulics), it can use compressed air to operate mechanical devices. This is called **pneumatics**. A truck carries its own air compressor and several tanks of compressed air, allowing equipment to operate without being directly connected to the engine.

Depending on the truck, compressed air can be used for:

| Equipment | How compressed air is used |
|---|---|
| [Service brakes (foot brakes)](brakes.md#air-and-spring-brakes) | Applies the wheel brakes. |
| [Parking brakes](brakes.md#why-the-parking-brake-works-the-other-way-around) | Compresses the springs to release the brakes. |
| Air suspension | Supports the vehicle and adjusts its ride height. |
| Gearbox | Operates gear-changing mechanisms in some transmissions. |
| Differential locks | Engages and disengages the locking mechanism on some axles. |
| Air horn | Produces sound by vibrating a diaphragm. |
| Trailer | Supplies compressed air to the trailer's own equipment. |

Unlike hydraulic oil, air can be released directly into the atmosphere after use. There is no need for a return pipe to carry it back to the compressor.

<span id="making-and-storing-compressed-air"></span>

## Producing and storing compressed air

An air compressor draws in atmospheric air and squeezes it into a smaller volume, increasing its pressure. On most conventional trucks, the compressor is driven by the engine.

The compressed air passes through an **air dryer** before entering the storage tanks, also called **reservoirs**. Removing moisture prevents water from accumulating in the system, causing corrosion or freezing in cold weather.

![The engine drives the compressor, which supplies air through the dryer to the reservoirs and pneumatic equipment.](img/truck-air-overview.svg "The compressed-air supply system.")

Truck air systems commonly operate at pressures of around 8–12 bar above atmospheric pressure, depending on their design. The reservoirs allow the equipment to continue operating temporarily even when the compressor is not supplying air.

<figure>
<img src="img/anatomy/truck-air-tanks.jpg" alt="Rear section of a truck chassis with a compressed-air reservoir." loading="lazy">
<figcaption>Compressed-air reservoir mounted on a truck chassis. <span class="sources"><a href="https://commons.wikimedia.org/wiki/File:A_truck_chassis_section.jpg">Panoha, Wikimedia Commons</a> · <a href="https://creativecommons.org/licenses/by-sa/3.0/">CC BY-SA 3.0</a> · Resized for the guide.</span></figcaption>
</figure>

### Regulating the pressure

Once the reservoirs are filled, there is no need to continue compressing air. Doing so would consume engine power unnecessarily and increase the pressure beyond what the system needs. A **governor** controls the compressor according to the pressure in the reservoirs. For example, it may stop compression at 12 bar (the **cut-out pressure**) and resume compression when the pressure falls to 10 bar (the **cut-in pressure**).

Many truck compressors are piston compressors driven directly by the engine's gears. Rather than mechanically disconnecting the compressor, the governor can hold its inlet valves open. The pistons continue moving, but air moves back and forth without being compressed to high pressure. This is called **unloading** and requires considerably less engine power.

### Purging the air dryer

The air dryer contains a material called a **desiccant**, which captures moisture from the compressed air. However, the desiccant can only retain a limited amount of moisture before it becomes saturated.

When the reservoirs reach the cut-out pressure, the governor unloads the compressor and simultaneously opens a valve in the air dryer called the **purge valve**. A small quantity of previously dried compressed air, stored specifically for this purpose, then flows backwards through the desiccant. As its pressure decreases, the dry air can take up moisture from the desiccant and carry it out into the atmosphere, restoring the dryer's effectiveness.

This process is called **purging**. The initial burst of escaping air also expels accumulated liquid water and oil from the dryer, producing the characteristic hiss often heard near trucks. Non-return valves prevent the main reservoirs from emptying.

When the pressure reaches the cut-in threshold, the purge valve closes and the compressor resumes supplying air through the dryer. This entire cycle is automatic and depends on reservoir pressure, regardless of whether the truck is moving or stationary.

![Charging and purging compared. During charging, the compressor supplies air through the dryer to the reservoirs. During purging, the compressor is unloaded and a dedicated purge volume supplies reverse airflow through the desiccant, while the main reservoir remains isolated.](img/truck-air-purge.svg "Charging and purging in a simplified dryer with a dedicated purge volume.")

<span class="sources">[Ontario air brake handbook: air supply subsystem](https://www.ontario.ca/document/official-air-brake-handbook/air-supply-subsystem)</span>

<span id="two-pressure-gauges"></span>

## Managing the air supply

To prevent a single air leak from disabling all the service brakes, trucks generally have two separate braking circuits, each with its own reservoir. In a common arrangement, the **primary circuit** supplies the rear axle brakes, while the **secondary circuit** supplies the front axle brakes. Although the two circuits have independent air supplies, pressing the brake pedal operates both circuits simultaneously. If one circuit loses pressure, protective valves preserve the air in the other, allowing some braking capability to remain.

The service brake circuits should not be confused with the trailer's service line, which carries a pneumatic braking command rather than supplying air directly to the brakes (see [Towing](towing.md#how-the-pedal-reaches-the-trailer)).

Protective valves also help prevent equipment such as air suspension from depleting the air needed for braking.

This explains why a truck's dashboard often features **two air pressure gauges**. These indicate the pressure available in the reservoirs, not the pressure currently being sent to the brakes.

After starting a truck whose reservoirs have lost pressure, the driver must wait for the compressor to rebuild a sufficient air supply before releasing the parking brake and moving off.

Repeated brake applications consume stored air. If the compressor cannot replace it quickly enough, the reservoir pressure falls. See [Air and spring brakes](brakes.md#air-and-spring-brakes) for what happens when insufficient air pressure is available, and [Towing](towing.md#how-the-pedal-reaches-the-trailer) for how air is supplied to the trailer.

<span class="sources">[Ontario air brake handbook: service brake subsystem](https://www.ontario.ca/document/official-air-brake-handbook/service-brake-subsystem)</span>

## What Carlito simulates

| Reading | How it is obtained |
| --- | --- |
| Primary and secondary air pressure | Separate modelled reservoirs, replenished while the engine runs and depleted by brake applications and trailer charging. |

<details><summary>Model parameters and limitations</summary>

Both circuits start at 7 bar and charge at 0.45 bar per second up to 12 bar. A full pedal application removes 0.70 bar from the primary circuit and 0.55 bar from the secondary circuit. A newly coupled trailer consumes air for eight seconds. The spring-brake model applies if either reservoir falls below 3 bar. These are simulator settings, not universal truck specifications. No ordinary air leaks, moisture or dryer/governor cycle are simulated. See [simulation parameters](simulation.md#air).

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `air_primary`, `air_secondary` | out | bar | The two modelled reservoir pressures; warning below 5 bar. |

## Related

- [Brakes](brakes.md#air-and-spring-brakes)
- [Towing](towing.md)
- [The trucks](truck.md)
