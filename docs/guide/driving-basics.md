[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Driving basics

<p class="lead">This page explains the pedals, steering wheel, gear selector and dashboard you
find in a car.</p>

## The controls

The **steering wheel** points the front wheels left or right. The right pedal is the
**accelerator**, sometimes called the gas pedal. Pressing it asks the engine to pull harder.
The **brake pedal** slows the car or holds it still while you keep your foot on it. In an
automatic it is the left pedal. In a manual it is the middle pedal, with a clutch pedal to its left.

The **parking brake** holds the car after you take your foot off the brake. It can be a hand lever,
a separate foot pedal or a switch. The **ignition key** or start button starts the engine.
When the car is stopped and the engine runs at its lowest steady speed, it is
[idling](glossary.md#idle).

<!-- widgets/cockpit.js: its data block cites the signals behind every control -->
<div class="widget an-widget" data-widget="cockpit"></div>

<div class="widget-limits" hidden>

Carlito works the clutch for you, including when you shift by hand. Only sloppyCAN operates the
key and indicators. With local controls the key stays at Ignition.
<!-- InputRouter: "local input is always Ignition"; turnL / turnR have no local source -->

</div>

## Automatic gear selector

In an **automatic**, you choose which way to go and the gearbox changes forward gears for you.
The selector may be a lever, a dial or a set of buttons. The letters are often written together
as **PRND** or **PRNDL**.

| Letter | Position | What it does |
| --- | --- | --- |
| **P** | Park | Locks the gearbox output to help hold the parked car. The parking brake also holds the car. |
| **R** | Reverse | Sends drive to the wheels so the car can go backwards. |
| **N** | Neutral | Disconnects drive to the wheels. The car can still roll on a slope. |
| **D** | Drive | Sends drive forward and lets the gearbox pick a gear. Some cars start to creep when you release the brake. |
| **L** | Low | Keeps the gearbox in a lower range so the car can pull harder at low speed or use the engine to slow down on a descent. |

Some selectors show numbers or a **+ / −** position for choosing gears. Heavy trucks often have
no P position and use a separate parking brake. See [Holding still](holding.md#parking) for the
parts that hold a parked vehicle.

## A manual gearbox and clutch

In a **manual**, the driver selects a numbered gear with a lever. First gear helps the car pull
away. Higher gears suit higher road speeds. Neutral lets the car roll freely, and R is reverse.

The left pedal works the **clutch**, which connects the engine to the gearbox. Pressing it
disconnects the engine so the driver can change gear or stop with a gear selected. Letting the
pedal back up smoothly lets the drive take up again. The [gearbox chapter](gearbox.md#what-a-gear-does)
shows why low and high gears behave differently.

## Dashboard, lights and signals

The **speedometer** shows road speed, usually in km/h or mph. The **tachometer**, or rev counter,
shows how fast the engine spins in [rpm](mechanical-basics.md#rotational-speed). A car can show zero
road speed while the rev counter still shows the engine turning. The fuel gauge shows how much fuel
is left. Warning lights report things such as a parking brake that is still on or an engine problem.
See the guide's chapters on [speed](position.md#speed) and [fuel](auxiliary.md#fuel) for how
these readings are measured.

The **indicators**, or turn signals, flash on one side to tell others you intend to turn or change
lanes. Brake lights come on when you brake, and headlights help you see the road and be seen.
The horn sounds to alert someone nearby.

## Controls in Carlito

See [Controls and who drives](controls.md#choosing-a-gear) for how the simulator selects gears
with local controls or sloppyCAN. The [cars](car.md), [trucks](truck.md) and [tractors](tractor.md)
chapters show the controls and equipment specific to each vehicle family.
