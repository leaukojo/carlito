[AI-GENERATED CONTENT AWAITING HUMAN REVIEW]

# Open questions and ideas

<p class="lead">This page lists what still needs to be checked, and ideas for future work.</p>

## Open questions

These are discrepancies between the simulator and its documentation or contract. Resolve the
intended behaviour before changing either.

### Does the CVT tractor need a parking pawl?

- **Current implementation:** both tractors inherit `park_pawl_torque = 33542` from the
  tractor baseline in `tools/gen_kenney_vehicles.gd`. The CVT specification
  (`tractor-cvt_spec.tres`) therefore has a pawl, and `Drivetrain.has_park_pawl`
  allows it to select P.
- **Discrepancy:** the `gear` input description in `contract/carlito_contract.json`
  and the [inventory](inventory.md) list a pawl only for the powershift tractor.
  [The tractors](tractor.md) describes the CVT's active standstill but does not
  specify its parking mechanism.
- **Decision needed:** keep the CVT's pawl and document it, or remove it from that
  vehicle's specification. Active standstill and a mechanical parking lock serve
  different purposes; the presence of one does not settle whether the other is fitted.

### Which trucks have roll stability control?

- **Current implementation:** all four truck specifications have non-empty
  `esc_roll_lift_g` tables (fire truck, garbage truck and both semi-tractor variants).
  `StabilityControl.roll_lift_g` uses these tables to determine the lateral acceleration
  at which the vehicle begins to lift a wheel.
- **Discrepancy:** the `esc_off` input description in the contract and the
  [inventory](inventory.md) restrict roll stability to semis and their trailers.
  [Driver aids](driver-aids.md#roll-stability-on-trucks) already describes the model
  in terms of trucks generally.
- **Next step:** confirm the intended equipment of the two rigid trucks, then
  reconcile the inventory and contract with it. Keep the towing vehicle's roll
  stability distinct from the trailer's independent controller.

## Simulator improvement ideas

### Model the air compressor's governor

The current model charges each reservoir at 0.45 bar/s while the engine runs, capped at
12 bar (`src/vehicles/truck/truck_telemetry.gd`). There is no separate cut-in and cut-out
cycle. [Compressed-air supply](truck-air.md#what-carlito-simulates) now documents this
simplification.

A future model could unload the compressor at the cut-out pressure, resume charging
at a lower cut-in pressure and, if useful for teaching, represent the air dryer's purge.

### Load guide scenarios in the simulator

A preset in [Forces on a vehicle](forces.md) could offer a button to open the same
situation in the simulator. The simulator already accepts a level and vehicle in its
web address (`?level=<id>&vehicle=<variant>`). The remaining work is to transfer the
applicable settings, such as speed, slope, ground, wind and driver aids, and choose
a suitable starting position.

## Guide improvement ideas

### Additional driving scenarios

The forces diagram represents one instant, with simplified tyre and drivetrain models.
It is not intended to reproduce the entire simulator. The following scenarios need
either an extension of that diagram, a dedicated widget or a runnable simulator
scenario. Existing chapter illustrations and widgets need not be duplicated.

| Page | Scenario | What a demonstration would need |
| --- | --- | --- |
| [Understeer and oversteer](understeer.md) | Handbrake turn | Rear-wheel braking and motion over time |
| [Clutch and torque converter](coupling.md) | Creep and stall speed | A torque converter under varying load |
| [Kinds of gearbox](gearbox-kinds.md) | The same start with four gearboxes | Acceleration and gear changes over time |
| [Differentials and four-wheel drive](differentials.md) | Open against locked differential | Wheel forces and differential choice on unequal grip |
| [Brakes](brakes.md) | Fade on a long descent | Continuous braking, heat accumulation and cooling |
| [ABS, traction and stability control](driver-aids.md) | Catching a spin | Vehicle yaw and stability control intervention |
| [Holding still](holding.md) | Auto hold | Pedal release, brake holding and pulling away over time |
| [Towing](towing.md) | A trailer following its truck; jackknife | Trailer dynamics, articulation and tyre forces |
| [Implements and the PTO](implements.md) | Ploughing a field | Draft and PTO loads and their effect on the vehicle |
| [Engine cooling](cooling.md) | Warming up | Engine temperature and thermostat operation over time |
| [Compressed-air supply](truck-air.md) | Using up and replenishing air | Reservoir pressures over time |
| [Position, heading and distance](position.md) | A lap of the compass | Movement and changing heading |
| [Controls and who drives](controls.md) | Key response | Steering and pedal input over time |

### Controls reference

The [controls chapter](controls.md) points readers to the simulator's pause menu,
which already lists the controls for the current vehicle and input device.
A guide reference could be generated from `ActionRegistry` if a separate,
searchable reference is useful, rather than maintaining duplicate shortcut lists.
