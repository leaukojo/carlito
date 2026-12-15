[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Compressed-air supply

<p class="lead">How a heavy truck makes, stores and distributes the compressed air that its brakes need.</p>

<div class="badges" role="group" aria-label="Vehicle families in Carlito">
<span class="badge no">Car</span>
<span class="badge yes">Truck</span>
<span class="badge no">Tractor</span>
</div>

## Making and storing compressed air

Unlike most cars, heavy trucks store the energy needed to apply their [service brakes](brakes.md#air-and-spring-brakes) in compressed-air reservoirs. This allows the driver to brake even if the engine has stopped.

A compressor, usually driven by the engine, draws in outside air and squeezes it into a smaller volume. This raises its pressure and temperature. The air passes through an air dryer, which removes moisture before the air reaches the reservoirs. Otherwise water could collect in the tanks and pipes, corrode components or freeze in cold weather.

The compressor does not need to keep supplying air once the reservoirs are charged. A governor controls when the compressor supplies air and when it unloads. As pressure falls, the compressor begins supplying air again. This reduces the power taken from the engine and prevents excessive pressure. The short hiss heard near many trucks when the compressor unloads is often the air dryer purging moisture.

[ILLUSTRATION PLACEHOLDER] Engine-driven compressor, governor, dryer with purge exhaust, supply reservoir, separate primary and secondary reservoirs with protective valves, two dashboard gauges and outlets towards the brakes and trailer.

<span class="sources">[Ontario air brake handbook: air supply subsystem](https://www.ontario.ca/document/official-air-brake-handbook/air-supply-subsystem)</span>

## Two pressure gauges

A truck usually has separate primary and secondary service-brake circuits. Protective valves and separate reservoirs help preserve a reserve in one circuit if another loses pressure. The dashboard therefore often shows two pressure readings, in bar or psi.

These gauges tell the driver how much pressure is available in the reservoirs, not how much pressure is currently being sent to the brake chambers. The driver checks that the system has built up enough pressure before moving off.

Pressing the foot brake admits air from the reservoirs to the brake chambers. Releasing the pedal vents that air to the atmosphere instead of returning it to the tanks. Holding a steady brake application in a sound system requires little additional air, whereas repeatedly pressing and releasing the pedal can consume air faster than the compressor replaces it.

Coupling a trailer also requires air to fill its reservoir. See [Towing](towing.md) for the connections. Other truck equipment, such as air suspension or pneumatic gear actuators, can also use compressed air, but brake supply has priority in suitably protected systems.

A low-pressure warning gives the driver time to stop safely. If the pressure holding the parking brake springs back falls too far, the spring brakes begin to apply. That is a last line of protection, not a substitute for stopping when the warning appears.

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
