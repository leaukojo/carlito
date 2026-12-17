[PAGE AWAITING REVIEW]


# Position, heading and distance

<p class="lead">This page explains how a vehicle determines its position, direction, speed and distance travelled, and how its computers measure the motion of its body.</p>

<div class="badges" role="group" aria-label="Vehicle families in Carlito">
<span class="badge yes" title="Position, heading, speed, distance and motion">Car</span>
<span class="badge yes" title="As for cars, plus engine hours">Truck</span>
<span class="badge yes" title="As for trucks, plus separate wheel and ground speeds">Tractor</span>
<span class="badge yes" title="Satellite visibility, fix status and motion">Drone</span>
</div>

A navigation system needs to know where the vehicle is on a map. A speedometer needs to know how fast it is moving. A stability control system needs to know how quickly the vehicle is turning. These are different measurements, and no single sensor is ideal for all of them.

<span id="where-it-is-gps"></span>

## Where it is: satellite navigation (GNSS)

The American Global Positioning System ([GPS](glossary.md#gps)) is one example of a **global navigation satellite system (GNSS)**. All such systems determine position using radio signals from satellites. For now, let's consider a receiver using just one system, such as GPS.

### How satellite navigation works

The receiver listens to the satellites; it does not transmit anything back. Each satellite broadcasts timing information and data from which the receiver can calculate where the satellite was when it sent the signal.

Radio signals travel at the speed of light. By measuring how long each signal took to arrive, the receiver can estimate its distance from the satellite. Finding a position from distances to known points is called **trilateration**.

To understand how the distances reveal a position, let's first assume that the receiver's clock is perfectly synchronised with the satellite clocks, and imagine that the receiver and satellites are all in the same flat plane. In this two-dimensional example, one distance measurement gives a circle of possible positions around a satellite. A second circle generally crosses the first at two points. A third measurement can identify which point is correct.

<div class="widget" data-widget="trilateration"></div>

In three dimensions, each distance measurement gives a sphere rather than a circle. Two spheres intersect along a circle, and a third generally reduces that circle to two possible positions. A spacecraft relying only on these distance measurements would need a fourth satellite to distinguish between the two points. A car's receiver, however, already has another piece of information: the car must be somewhere near the Earth's surface, whose shape and position are known. This is often enough to rule out one of the two points.

<div class="widget" data-widget="trilateration-3d"></div>

<details><summary>What data does a GPS satellite transmit?</summary>

A GPS satellite continuously broadcasts a **navigation message**. It does not send its current coordinates directly: instead, it sends mathematical parameters that allow the receiver to calculate the satellite's position at the time the signal was transmitted.

| Data | Purpose |
|---|---|
| Timing information | Identifies when parts of the signal were transmitted. |
| **Ephemeris** | Precise orbital parameters describing the transmitting satellite's orbit. |
| Clock corrections | Account for small errors in the satellite's clock. |
| **Almanac** | Approximate orbital information about the entire constellation, helping the receiver find other satellites. |
| Satellite health | Indicates whether a satellite should be used for navigation. |
| Ionospheric model | Helps estimate delays caused by the electrically charged upper atmosphere. |
| UTC parameters | Allow GPS time to be converted to Coordinated Universal Time (UTC), the basis of civil time. |

The traditional civilian GPS signal (L1 C/A) carries this message at just 50 bits per second. A frame of 1,500 bits takes 30 seconds to transmit and is divided into five subframes:

| Subframe | Main contents |
|---|---|
| 1 | Satellite clock corrections and health information. |
| 2–3 | Ephemeris. |
| 4–5 | Almanac and other system information, spread across successive frames. |

The clock and ephemeris data repeat every 30 seconds, while the full 25-frame cycle takes 12 minutes 30 seconds. A receiver starting without up-to-date orbital information must wait to receive it, although it does not need the entire almanac before calculating a position. Newer GPS signals use different message formats and data rates.

Despite this low data rate, GPS can measure signal delays much shorter than the duration of a single message bit. The distance measurements use a much faster repeating digital pattern transmitted alongside the navigation data (see [How GNSS measures signal travel time](#satellite-geometry-and-positioning-accuracy)).

<span class="sources">[ESA: GPS navigation message](https://gssc.esa.int/navipedia/index.php/GPS_Navigation_Message) · [ESA: GPS satellite position calculation](https://gssc.esa.int/navipedia/index.php/GPS_and_Galileo_Satellite_Coordinates_Computation)</span>

</details>

### Correcting the receiver's clock

The satellites carry extremely accurate atomic clocks. A car's GNSS receiver uses a much cheaper clock based on the regular vibrations of a quartz crystal. Its clock can drift, so we can no longer assume that it is perfectly synchronised with the satellites.

Light travels about 300 metres in one microsecond (one millionth of a second). Since the receiver uses the same clock for all satellites, a clock error affects every distance measurement by the same amount. For example, if its clock is one microsecond ahead, every satellite appears 300 metres farther away than it really is. These apparent distances are called **pseudoranges** (in navigation and radar, *range* refers to the distance between a sensor and an object).

Return to the two-dimensional example. With only two satellites, the circles can still intersect when the clock is wrong, giving a plausible but incorrect position. Adding a third satellite can expose the error: the three circles no longer meet at a single point.

The receiver can add or subtract the same distance from all three pseudoranges until the circles meet. This correction reveals both its position and its clock error.

<div class="widget" data-widget="gps-clock"></div>

#### From three spheres to four

In the two-dimensional example, there are three unknowns: two position coordinates and the clock error. In three dimensions, there are four: three position coordinates and the clock error. This is why a receiver using a single GNSS system normally needs at least four satellites to obtain a **3D fix**, a position including height. This model is simplified: it assumes that the receiver's clock error is the only source of measurement error. In reality, atmospheric delays, reflected signals and other effects also introduce errors, as explained in [Satellite geometry and positioning accuracy](#satellite-geometry-and-positioning-accuracy).

The underlying principle remains the same: additional satellite measurements provide more information, which can help the receiver reduce the effects of measurement errors.

<div class="widget" data-widget="gps-clock-3d"></div>

Since a normal GNSS position fix also determines the receiver's clock error, it provides accurate time as well as position. Vehicles can use this time to set the dashboard clock and synchronise electronic systems.

<details><summary>How receivers deal with fewer satellites</summary>

With three satellites and an unknown clock error, the possible positions form a curve in space: each assumed clock error gives different possible positions.

If the receiver assumes a known height, for example from its last reliable position, it can look for points where this curve crosses the surface at that height. Unlike a measured satellite distance, the assumed height is unaffected by the clock error. The receiver can then determine its horizontal position and clock error, using its last known position to help choose between candidates if necessary. This is called a **2D fix**. An incorrect assumed height can also introduce horizontal position errors.

| Satellites | Receiver clock | Height | Possible positions |
|---|---|---|---|
| 2 | Known | Unknown | A circle |
| 2 | Known | Known | Generally two points |
| 3 | Unknown | Unknown | A curve in space |
| 3 | Unknown | Known | One or more isolated points (2D fix) |
| 4 | Unknown | Unknown | Normally one point (3D fix) |

With only one or two satellites, a receiver needs additional information to estimate its position (see [Combining sensors](#combining-sensors)).

For a receiver installed at a known, fixed location, even one satellite is enough to correct its clock: the receiver can calculate how long the signal should take to arrive. This is called a **time-only fix** and is particularly useful for telecommunications infrastructure.

</details>

<span class="sources">[ESA: an intuitive approach to GNSS positioning](https://gssc.esa.int/navipedia/index.php/An_intuitive_approach_to_the_GNSS_positioning) · [ESA: code-based positioning](https://gssc.esa.int/navipedia/index.php/Code_Based_Positioning_%28SPS%29) · [ESA: clock modelling](https://gssc.esa.int/navipedia/index.php/Clock_Modelling) · [ESA: GNSS time references](https://gssc.esa.int/navipedia/index.php/Time_References_in_GNSS) · [IEICE: multi-GNSS positioning](https://globals.ieice.org/en_transactions/communications/10.23919/transcom.2024EBI0001/_f) · [ESA: receiver operations and 2D/3D positioning](https://gssc.esa.int/navipedia/index.php/Receiver_Operations) · [u-blox: receiver startup and time mode](https://content.u-blox.com/sites/default/files/products/documents/u-blox6-GPS-GLONASS-QZSS-V14_ReceiverDescrProtSpec_%28GPS.G6-SW-12013%29_Public.pdf)</span>

### Satellite constellations

Four independent GNSS systems provide worldwide coverage. Each uses a group of satellites arranged in carefully planned orbits, called a **satellite constellation**.

| System | Operated by | Satellite orbits |
|---|---|---|
| GPS | United States | About 20,200 km above the Earth. |
| GLONASS | Russia | About 19,100 km, with orbits inclined more steeply to the equator than GPS. |
| Galileo | European Union | About 23,200 km. |
| BeiDou | China | A mixture of medium-altitude orbits and higher orbits, including satellites that remain above the same region of the Earth. |

Each system has its own ground stations and radio signals, allowing countries to provide navigation services without relying on another country's satellites. Japan's QZSS and India's NavIC provide regional services.

All four global systems use similar radio frequencies (roughly 1.2–1.6 GHz). Buildings can block GNSS reception even where phones and FM radios still work: satellite signals are extremely weak after travelling thousands of kilometres, while phone masts are much closer and FM radio uses lower frequencies that generally pass through and around obstacles more easily.

A **multi-constellation GNSS receiver** can listen to several systems at once. When buildings block part of the sky, this increases the chances of finding enough satellites in the remaining visible area.

Each constellation has its own reference clock. When combining signals from different constellations, the receiver must also account for differences between their time references. If these differences are not already known, they introduce additional unknowns, which require additional satellite measurements.

<span class="sources">[United Nations: global and regional navigation systems](https://www.unoosa.org/oosa/en/ourwork/psa/schedule/2024/united-nations-workshop-on-gnss-and-related-space-technologies-in-support-of-urban-sustainability-challenges.html) · [ESA: GPS orbits](https://gssc.esa.int/navipedia/index.php/GPS_Space_Segment) · [ESA: GLONASS orbits](https://gssc.esa.int/navipedia/index.php/GLONASS_Space_Segment) · [ESA: Galileo orbits](https://gssc.esa.int/navipedia/index.php/Galileo_Space_Segment) · [BeiDou: system architecture](https://en.beidou.gov.cn/SYSTEMS/System/) · [ESA: GNSS signal frequencies](https://gssc.esa.int/navipedia/index.php/GNSS_signal) · [GPS.gov: signal blockage and accuracy](https://www.gps.gov/gps-accuracy)</span>

### Latitude and longitude

A position on Earth is commonly expressed using two angles: **latitude** (north or south of the equator) and **longitude** (east or west of a chosen reference line). Lines of constant latitude are called **parallels**, while lines of constant longitude are called **meridians**. The prime meridian runs through Greenwich, London, and defines zero longitude.

Latitude ranges from −90° to +90°. Longitude is normally expressed from −180° to +180°; adding or subtracting 360° describes the same meridian.

GPS uses a geographical reference system called **WGS 84**. It models the Earth as a slightly flattened sphere, called an **ellipsoid**: the equatorial radius is about 6,378 km and the polar radius about 6,357 km. GLONASS, Galileo and BeiDou use their own closely aligned reference systems, whose coordinates can be converted to WGS 84.

The same angles can be expressed in decimal degrees or in degrees, minutes and seconds: one degree contains 60 minutes, and one minute contains 60 seconds.

Latitude and longitude alone cannot distinguish a car from a drone hovering above it. A third coordinate is needed: the **ellipsoidal height**, measured perpendicular to the surface of the reference ellipsoid. This is not the height above the ground or above sea level, because neither of those surfaces coincides exactly with the ellipsoid.

A degree of latitude corresponds to roughly 111 km on the Earth's surface. A degree of longitude corresponds to roughly the same distance at the equator, but a shorter distance nearer the poles, where the lines of longitude converge. Near Paris, a degree of longitude covers only about 73 km.

![Meridians converge towards both poles. The highlighted meridians are 30 degrees apart; a separate scale compares the distance per degree of longitude at the equator, at the latitude of Paris and at the north pole.](img/latitude-longitude.svg)

Assuming the coordinates are accurate, five decimal places of latitude allow positions about one metre apart to be written down. For engineering calculations, coordinates in metres are often easier to use than angles. A tractor's guidance computer, for example, can plan its next pass exactly three metres from its previous one.

A **map projection** converts positions on the curved Earth into two coordinates on a flat surface. One of the best-known examples is the Mercator projection, a version of which is used by Google Maps in its flat map view. It makes regions near the poles appear much larger than they really are. Other projections make different compromises: no flat map can preserve all shapes, areas and distances. A three-dimensional **Cartesian coordinate system** instead describes a position using distances along three perpendicular axes.

| Coordinate system | How the position is expressed |
|---|---|
| Geographical (WGS 84) | Latitude, longitude and height above the reference ellipsoid. |
| Earth-centred Cartesian (ECEF) | Three coordinates (X, Y, Z) in metres, with the origin at the centre of the Earth. |
| Universal Transverse Mercator (UTM) | Easting and northing (eastward and northward coordinates) in metres within a geographical zone. |
| Local Cartesian (ENU: east, north, up) | Three coordinates in metres along axes pointing east, north and up at a chosen reference point. |

UTM divides most of the Earth's surface into numbered zones, normally six degrees of longitude wide. The zone number and hemisphere (north or south of the equator) identify which part of the Earth the easting and northing refer to.

Select a position on the map to see its geographical, UTM and Earth-centred Cartesian coordinates. The conversions use WGS 84, although the interactive globe is drawn as a sphere.

<div class="widget" data-widget="latlon-globe"></div>

<details><summary>Geodetic and geocentric latitude</summary>

Because the Earth is slightly flattened, there are two ways to define latitude:

- **Geocentric latitude:** the angle between the equatorial plane and a line from the centre of the Earth to the point.
- **Geodetic latitude:** the angle between the equatorial plane and a line perpendicular to the reference ellipsoid at that point.

![Cross-section of the reference ellipsoid, showing the angle of the line from the Earth's centre and the angle of the perpendicular to the surface at the same point. Flattening is exaggerated.](img/geodetic-latitude.svg)

For a point on the WGS 84 ellipsoid, the two angles can differ by up to approximately 0.19°. GNSS position coordinates expressed in latitude and longitude normally use geodetic latitude. Longitude is unaffected by this distinction.

<span class="sources">[NGA: WGS 84](https://earth-info.nga.mil/?action=wgs84&amp;dir=wgs84) · [ESA: GNSS reference frames](https://gssc.esa.int/navipedia/index.php/Reference_Frames_in_GNSS) · [ESA: Cartesian and ellipsoidal coordinates](https://gssc.esa.int/navipedia/index.php/Cartesian_and_ellipsoidal_coordinates)</span>

</details>

<details><summary>Reference surfaces and local coordinates</summary>

Imagine a drone flying over a mountain. Its height above the ground tells the pilot how much clearance it has, while its altitude above sea level is useful for navigation. Both describe the same position, but they measure height from different surfaces.

The reference ellipsoid is a smooth mathematical shape, chosen to approximate the Earth. It is convenient for calculating positions, which is why GNSS uses it. However, it does not accurately represent mean sea level everywhere.

Measuring altitude above sea level is straightforward at the coast, but inland we need to know where sea level would be if the ocean extended beneath the land. The **geoid** is a model of the surface of this imaginary ocean, calculated from the Earth's gravity.

Unlike the smooth reference ellipsoid, the geoid has an irregular shape because the Earth's mass is unevenly distributed and its gravitational pull varies from place to place. [This visualisation from the European Space Agency (ESA)](https://visuals.earth.esa.int/data/geoid) shows the geoid with its irregularities greatly exaggerated.

There are therefore three useful ways to describe height:

- **Ellipsoidal height:** measured from the reference ellipsoid. This is the height GNSS directly calculates.
- **Altitude above mean sea level:** measured relative to the geoid, or a similar reference surface. A GNSS receiver can use a geoid model to convert ellipsoidal height into altitude.
- **Height above ground:** measured from the terrain directly below the vehicle. A drone can estimate it using a terrain map or measure it using a downward-facing distance sensor.

The geoid can lie above or below the ellipsoid by about 100 metres in some regions.

A tractor's satellite-based guidance system receives signals from the same GNSS satellites as a car's navigation system, but it needs much greater accuracy (see [Accuracy and agricultural guidance](#accuracy-and-agricultural-guidance)). Its guidance computer can convert the measured position into local coordinates for calculations within a field. For example, it can use the field entrance as a reference point and describe the tractor's position in metres east, north and up from there. This is the local **ENU** coordinate system: a different way to express a position, not a different satellite navigation system.

The east and north axes lie in a flat plane tangent to the ellipsoid at the reference point (or parallel to that plane if the reference point is above the ellipsoid). The up axis is perpendicular to the plane. The plane does not follow the slopes of the field: a tractor driving over a hill changes its up coordinate.

<span class="sources">[ESA: Cartesian and ellipsoidal coordinates](https://gssc.esa.int/navipedia/index.php/Cartesian_and_ellipsoidal_coordinates) · [ESA: local east, north and up coordinates](https://gssc.esa.int/navipedia/index.php/Transformations_between_ECEF_and_ENU_coordinates) · [ESA: map projections](https://gssc.esa.int/navipedia/index.php?title=Regional_Datums_and_Map_Projections) · [USGS: map projection trade-offs](https://www.usgs.gov/faqs/how-are-different-map-projections-used) · [Google Maps: map coordinates](https://developers.google.com/maps/documentation/javascript/coordinates) · [NOAA: what is the geoid?](https://oceanservice.noaa.gov/facts/geoid.html)</span>

</details>

### Satellite geometry and positioning accuracy

Correcting the receiver's clock does not eliminate every error in the measured distances:

- **Measurement precision:** radio signals travel about 30 centimetres in one nanosecond (one billionth of a second).
- **Atmospheric delays:** the atmosphere slows radio signals by different amounts depending on the conditions and the path they take.
- **Signal reflections (multipath):** signals can bounce off buildings. A reflected signal travels farther than a direct signal and can also interfere with it.
- **Satellite clocks and positions:** even atomic clocks have small errors, and the orbital information broadcast by satellites is not perfectly accurate.

Unlike the receiver's clock error, which affects all distance measurements by the same amount, these errors can affect each satellite measurement differently. A single correction cannot remove them all, making them more difficult to deal with.

The arrangement of the satellites also matters. In the two-dimensional example, an uncertain distance gives a narrow band rather than an exact circle. When satellites are well spread apart, the bands can cross at large angles, leaving a small region of possible positions. When satellites are close together, the same bands overlap over a much larger region.

![Two-dimensional example with the same distance uncertainty for both satellites. When the satellites are widely separated, their distance bands intersect in a small region. When they are close together, the region is much wider.](img/satellite-geometry.svg)

**Dilution of precision (DOP)** describes how satellite geometry amplifies distance measurement errors. Horizontal dilution of precision (HDOP) describes this effect for the horizontal position. For the same distance measurement uncertainty, an HDOP of 4 means twice the horizontal position uncertainty of an HDOP of 2.

A vehicle in a narrow canyon or a street surrounded by tall buildings may still receive enough satellite signals to calculate a position, but the restricted view of the sky can result in poor satellite geometry.

<span class="sources">[ESA: positioning error and dilution of precision](https://gssc.esa.int/navipedia/index.php/Positioning_Error)</span>

<details><summary>How GNSS measures signal travel time</summary>

Navigation satellites transmit continuously. To measure the delay, the receiver uses repeating digital patterns in their signals, called **ranging codes**. It generates a copy of the pattern and shifts it in time until it matches the received signal. Comparing the two patterns in this way is called **correlation**.

The time shift, together with the timing information broadcast by the satellite, allows the receiver to estimate how long the signal took to arrive. Electronic noise makes the match less precise, but the receiver can improve its estimate by comparing many parts of the pattern. It can even estimate the timing to a fraction of the interval between digital samples.

When a reflected signal overlaps the direct signal at the antenna, the best match with the receiver's own pattern can shift away from the true arrival time. The receiver may still decode the digital information correctly while measuring the wrong distance.

For finer distance measurements, the receiver can also examine the radio wave itself, as described in [Accuracy and agricultural guidance](#accuracy-and-agricultural-guidance).

<span class="sources">[ESA: GNSS basic observables](https://gssc.esa.int/navipedia/index.php/GNSS_Basic_Observables) · [ESA: signal correlation and tracking](https://gssc.esa.int/navipedia/index.php/Baseband_Processing) · [ESA: multipath](https://gssc.esa.int/navipedia/index.php/Multipath)</span>

</details>

### Accuracy and agricultural guidance

A position error of a few metres may be acceptable for showing a car on a road map. It is much less useful to a tractor that needs to drive beside its previous pass through a field without leaving an untreated strip or covering the same ground twice.

A fixed GNSS receiver, called a **base station**, is installed at a precisely known location. Its measurements help correct errors that affect both the base station and a nearby tractor's receiver. The tractor receives data from the base station over a separate communication link, such as a radio connection or a mobile internet connection.

**Real-time kinematic positioning (RTK)** also measures the phase of the radio wave, meaning where the signal is within a wave cycle. A fraction of a cycle represents a much smaller distance than ordinary measurements of signal travel time can reliably distinguish. The receiver compares its phase measurements with those from a reference station and determines how many complete cycles are involved. Under suitable conditions, RTK can achieve centimetre-level positioning.

Accurate positioning allows a guidance computer to follow a planned line across a field. The computer can send corrections to the steering system, and the operator can concentrate on the implement. Position information can also help compatible implements avoid applying seed or fertiliser twice in the same area (see [Implements and the PTO](implements.md)).

<span class="sources">[ESA: RTK fundamentals](https://gssc.esa.int/navipedia/index.php/RTK_Fundamentals) · [GPS.gov: accuracy and error sources](https://www.gps.gov/gps-accuracy) · [John Deere: precision agriculture and guidance](https://www.deere.com/en-us/products-solutions/technology-solutions/precision-ag-technology/precision-essentials)</span>

## Heading

The [heading](glossary.md#heading) is the compass direction in which the vehicle points: 0° for north, 90° for east, 180° for south and 270° for west.

A GNSS receiver with a single antenna can measure its direction of movement, called the **course over ground**. This is not necessarily the heading: a car pointing north while reversing travels south, and a sliding car can move sideways. Even in ordinary cornering, [tyre slip angles](slip.md#slip-angle-across-the-wheel) can make the direction of movement differ from the heading. When stationary, there is no course over ground to measure.

There are several ways of measuring heading:

- An electronic compass measures the Earth's magnetic field. Its reading must be corrected for the difference between magnetic north and true north, and nearby steel or electrical equipment can disturb it.
- A [gyroscope](#turning) measures how quickly the vehicle rotates. The computer can track changes from a known heading, although small measurement errors accumulate over time.
- A satellite navigation system can use two antennas mounted a known distance apart along the vehicle's body. If one antenna is closer to a satellite than the other, the signal travels a slightly shorter distance to reach it. Comparing the radio-wave phases at both antennas reveals this difference in distance once the number of complete wave cycles is known. Using measurements from several satellites, the receiver can determine the orientation of the line between the antennas and therefore the vehicle's heading. This works even while stationary, which is useful for slow-moving agricultural machinery.

<span class="sources">[VectorNav: dual-antenna GNSS heading](https://www.vectornav.com/solutions/gnss-compassing)</span>

## Speed

In most modern cars, the speed displayed on the dashboard is calculated from the [wheel-speed sensors](electronics-basics.md#speed-and-position-measurement) also used by ABS, rather than from satellite navigation. When a tyre rolls freely, each revolution moves the car by approximately one tyre circumference. The computer uses the number of revolutions per second and the tyre's expected rolling circumference to estimate road speed. Some cars instead measure the rotation of the gearbox output shaft and account for the gearing between it and the wheels.

As explained in [Slip and the grip curve](slip.md#slip-ratio-along-the-wheel), the rotation of a wheel does not always reflect the movement of the vehicle. Comparing several wheel sensors helps: during wheelspin in a two-wheel-drive car, the non-driven wheels may give a better estimate. If all four wheels slip simultaneously, the computer can use acceleration measurements to help estimate the car's actual speed.

Although cars do not typically use GNSS for the dashboard speed reading, it provides an independent measurement of speed. An approaching ambulance's siren sounds higher-pitched than a receding one: this is the **Doppler effect**. A GNSS receiver measures similar frequency shifts in satellite signals and accounts for the satellites' motion to determine its own speed and direction of travel, independently of tyre size and wheelspin.

<span class="sources">[HELLA: wheel-speed sensors](https://www.hella.com/techworld/en/technical/sensors-and-actuators/check-and-change-abs-and-wheel-speed-sensors/) · [Texas Instruments: vehicle speed sensors](https://www.ti.com/lit/wp/szzy013a/szzy013a.pdf) · [ESA: GNSS position and velocity measurements](https://gssc.esa.int/navipedia/index.php/GNSS_Receivers_General_Introduction)</span>

### Why a speedometer can read high

Tyre size also affects wheel-based speed measurements. A larger tyre needs fewer revolutions to cover the same road. If the computer still uses the original, smaller circumference, it underestimates the speed. Smaller or worn tyres have the opposite effect. The same error affects the calculated [distance travelled](#distance-and-time).

Many road vehicle speedometers intentionally indicate a slightly higher speed than the vehicle's actual speed. UN Regulation No. 39 requires the indicated speed not to be lower than actual speed under its specified approval test conditions, and limits how much higher it may be. Manufacturers therefore allow a margin for differences in tyre rolling circumference and other measurement errors. The rule does not guarantee an accurate reading under every possible condition or after fitting tyres of a different size.

<span class="sources">[UN Regulation No. 39: speedometer and odometer equipment](https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX%3A42025X1902)</span>

### Why tractors measure two speeds

A tractor pulling a plough needs its tyres to exert a large force on the soil. As the tyres and soil deform or slide, the driven wheels turn faster than the tractor advances. Some slip is normal, but excessive slip wastes energy, slows the work and can damage the soil. To measure it, tractors compare two speeds:

- **Wheel speed** is the speed calculated from the driven wheels' rotation and their effective rolling circumference.
- **Ground speed** is how fast the tractor is actually advancing. It can be measured independently using satellite navigation or a radar directed at the ground.

If the wheels turn as though the tractor were travelling at 10 km/h but it actually travels at 8.5 km/h, it covers only 85% of the distance it would cover without slip. An agricultural wheel-slip display using this convention reports 15% slip.

Agricultural displays often calculate slip as a percentage of wheel speed, as in this example. The general [slip ratio](slip.md#slip-ratio-along-the-wheel) used elsewhere in this guide instead uses ground speed as the reference, so the percentages are not interchangeable.

### Ground-speed radar

A ground-speed radar can measure speed even without satellite reception. The sensor transmits microwaves diagonally towards the soil and receives the reflected signal. As the tractor moves, the Doppler effect changes the frequency of the echo. The faster the tractor moves, the larger the shift.

![Side view of a tractor travelling forwards. A ground-speed radar under the chassis directs a beam diagonally forwards towards the soil and receives the reflected microwaves.](img/ground-speed-radar.svg)

The radar measures motion along the beam, so the computer uses the known mounting angle to calculate forward ground speed on level ground. Changes in this angle or in the reflecting surface can affect the reading.

Ground speed also matters to the implement. A seed drill or fertiliser spreader must adjust the amount it applies to the area actually covered, not the number of wheel turns. See [Implements and the PTO](implements.md).

<span class="sources">[DICKEY-john: Radar III ground-speed sensor](https://dickey-john.com/products/sensors/speed-sensors/radar-iii-speed-sensor/) · [John Deere: wheel and ground speed sources](https://displaysimulator.deere.com/onscreen_help/4640/current/en/seedstar/diagnostics_machine_speeds.htm) · [John Deere: selecting the speed source](https://displaysimulator.deere.com/onscreen_help/4640/current/en/seedstar/advanced_settings_information_and_settings_speed.htm)</span>

## Distance and time

An [odometer](glossary.md#odometer) records the total distance travelled. A wheel-based odometer uses the same principle as a wheel-based speedometer: it adds a predetermined distance for every revolution.

The tyre-size errors described above affect the distance reading too. Wheelspin adds revolutions without a corresponding increase in distance. In the widget, 30% wheelspin means that the wheel speed is 30% higher than the ground speed.

<div class="widget" data-widget="odometer"></div>

### Electronic odometers

Modern odometers receive electronic speed or distance measurements from other control units, such as the ABS controller. The accumulated distance is stored in **non-volatile memory**, which retains its contents even when electrical power is removed.

A wheel-based odometer inherits the limitations of the wheel-based speed estimate described above. Navigation systems can also estimate distance using GNSS, but satellite reception is not always available. The two systems do not necessarily use the same measurements.

<span class="sources">[Mercedes-Benz service information: calculating travel distance from wheel sensors](https://emdi.app/en/documents/gf5430p3041rq) · [UN Regulation No. 39: speedometer and odometer equipment](https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX%3A42025X1902)</span>

Many working vehicles also have an [hour meter](glossary.md#hour-meter), which records engine operating time even while the vehicle is stationary. See [Engine hours](auxiliary.md#engine-hours) for its use in scheduling maintenance.

## Acceleration and turning

Wheel sensors measure the rotation of the wheels, but a stability control system needs to know how the vehicle's body is moving. Two types of sensors provide this information: accelerometers measure acceleration, and gyroscopes measure rotation rate. They are often combined in an **inertial measurement unit (IMU)**. A six-axis IMU measures acceleration along three axes and rotation about those same three axes.

### Acceleration

Acceleration describes how quickly velocity changes. A vehicle accelerates when its speed changes or when its direction of travel changes, even at constant speed. Acceleration is measured in metres per second per second (m/s²).

An [accelerometer](glossary.md#accelerometer) contains a tiny suspended mass that moves relative to its housing when the housing accelerates. Electronics measure that displacement (see [Accelerometers](electronics-basics.md#accelerometers)).

In a vehicle, acceleration can be measured along three directions:

- **Longitudinal:** forwards and backwards, for example when accelerating or braking.
- **Lateral:** sideways, for example when cornering at steady speed.
- **Vertical:** upwards and downwards relative to the vehicle, for example when driving over a bump.

One g corresponds to about 9.81 m/s² (see [Speed and acceleration](mechanical-basics.md#speed-and-acceleration)). Braking from 100 km/h to a standstill in four seconds produces an average longitudinal acceleration of about −7 m/s², or −0.7 g. The minus sign indicates acceleration opposite to the vehicle's forward direction.

<details><summary>Why an accelerometer reads 1 g while standing still</summary>

An accelerometer does not directly measure the rate at which its velocity changes relative to the Earth. It measures the effect of forces other than gravity on its suspended mass.

When a sensor is sitting on a table, gravity pulls its tiny mass downwards while the suspension holds it up. The resulting deflection produces a reading of about 1 g along its upward measurement axis, even though its position is not changing.

If the whole sensor is dropped, gravity accelerates both the housing and the suspended mass downwards together. Ignoring air resistance, the suspension no longer needs to support the mass, so the accelerometer reads zero.

On a slope, part of the 1 g reading lies along the vehicle's longitudinal axis. A stationary car pointing up a 10° slope would report about +1.7 m/s² along its forward axis, as though it were accelerating forwards on level ground.

To calculate the actual change in velocity, the computer must remove the contribution of gravity along each axis. This contribution changes as the vehicle tilts. A gyroscope can help track that tilt, while wheel speed and GNSS measurements help distinguish tilt from acceleration. When the vehicle is stationary, the accelerometer itself provides a gravity reference. The computer combines these measurements, as explained in [Combining sensors](#combining-sensors).

<span class="sources">[VectorNav: attitude and accelerometer measurements](https://www.vectornav.com/resources/inertial-navigation-primer/theory-of-operation/theory-ahrs)</span>

</details>

### Turning

In a miniature electronic gyroscope, rotation deflects a continuously vibrating mass sideways. This is called the Coriolis effect (see [Yaw-rate sensors](electronics-basics.md#yaw-rate-sensors)). Three gyroscope axes allow a computer to measure all three types of vehicle rotation:

| Rotation | What happens |
| --- | --- |
| [Yaw](glossary.md#yaw) | The nose turns left or right, as seen from above. |
| [Pitch](glossary.md#pitch) | The nose rises or dips, for example under acceleration or braking. |
| [Roll](glossary.md#roll) | One side of the vehicle rises relative to the other, for example during cornering. |

![Two simplified inertial sensor mechanisms. The accelerometer housing accelerates to the right while a suspended mass deflects to the left relative to the housing. In the gyroscope, a mass vibrating horizontally is deflected sideways when the sensor rotates.](img/imu-sensors.svg)

Yaw rate is a rate of rotation, not a compass direction. A car travelling straight east has zero yaw rate, while a car spinning on ice can have a large yaw rate even at nearly zero forward speed. [Electronic stability control](driver-aids.md#stability-control) uses yaw rate and lateral acceleration to detect when the car is not responding to the driver's steering as expected.

## Impacts

A collision can stop a vehicle far more abruptly than its brakes can. A car travelling at 50 km/h that stops over half a metre undergoes about 20 g of deceleration if the deceleration is constant. Crumple zones, seat belts and airbags help reduce the forces on the occupants by increasing the distance and time over which they come to a stop.

The airbag controller uses accelerometers and other sensors to determine whether a collision is severe enough to require deployment. A pothole can produce a brief, high acceleration without being a serious collision. The computer must therefore examine how the acceleration develops over time, rather than simply comparing it with a threshold.

<span class="sources">[NHTSA: airbag activation and crash characteristics](https://www.nhtsa.gov/vehicle-safety/air-bags)</span>

<details><summary>How airbag systems avoid unintended deployment</summary>

Detecting a collision correctly is only part of the problem. The airbag controller must also prevent a failure in its own electronics from causing an unintended deployment. Depending on the design, an independent **safing** function checks whether the conditions for deployment are plausible before the controller can activate the restraints. Separate monitoring circuitry and redundant processing can reduce the chance that a single fault will cause an unintended activation.

The controller runs diagnostic checks on sensors, wiring, electronics and firing circuits. If it detects a fault, it can illuminate the airbag warning lamp. A reserve of electrical energy, usually stored in capacitors, allows the system to operate for a short time if the vehicle's normal electrical supply is interrupted during the crash.

These are examples of **functional safety**: designing the complete system so that faults do not easily lead to dangerous behaviour. The exact architecture and deployment decisions vary between vehicles.

<span class="sources">[HELLA: airbag system design and diagnostics](https://www.hella.com/techworld/sg/technical/car-electronics-and-electrics/car-airbag-system/) · [NXP: airbag reference platform](https://community.nxp.com/t5/NXP-Designs-Knowledge-Base/RDAIRBAGPSI5-Airbag-Reference-Platform/ta-p/1119765) · [NXP: airbag power supply and safing](https://www.nxp.com/products/power-management/pmics-and-sbcs/12-v-24-v-and-48-v-sbc-solutions/airbag-power-supply-and-psi5-sensor-interface%3AMC33789)</span>

</details>

## Combining sensors

A car parked overnight can remember its last known position and use it as a starting estimate when it is restarted, assuming it has not been moved. Once the car starts moving, its other sensors can help track how its position changes.

Satellite navigation, wheel sensors, accelerometers and gyroscopes all provide different clues about the vehicle's motion. Combining their measurements to obtain a more reliable estimate is called **sensor fusion**.

![A navigation computer combines wheel rotation and inertial measurements to predict movement, then corrects the estimate using satellite measurements when available.](img/navigation-sensor-fusion.svg)

Wheel sensors, gyroscopes and accelerometers can track movement continuously, even between GNSS position updates, but their errors can accumulate. GNSS provides an independent position reference. A navigation computer uses wheel rotation to estimate distance moved, gyroscopes to track turns and accelerometers to track changes in motion. When a new GNSS position arrives, the computer compares it with its prediction and corrects the estimate, giving more weight to whichever information is more reliable.

In a tunnel, a car can continue estimating its position from its own sensors. This is called [dead reckoning](glossary.md#dead-reckoning). Without an external position reference, the estimate becomes less reliable until satellite reception returns. Conversely, the computer can treat a sudden satellite position jump with suspicion if its other sensors show no corresponding movement.

Many systems use a mathematical technique called a **Kalman filter** or a related method to make these predictions and corrections. The navigation application may also use the road map to identify the most likely road, a technique called **map matching**.

<span class="sources">[u-blox: automotive GNSS and dead reckoning](https://www.u-blox.com/en/car-navigation-gnss) · [VectorNav: satellite and inertial navigation](https://www.vectornav.com/resources/inertial-navigation-primer/theory-of-operation/theory-gpsins)</span>

## What Carlito simulates

Carlito already knows the position, orientation and velocity of each vehicle body from the physics simulation. Many of the readings that a real vehicle must estimate using sensors can therefore be calculated directly.

The simulated world's origin corresponds to a position in Paris. Carlito converts the horizontal coordinates, measured in metres, into latitude and longitude. Moving east or west changes longitude, and moving north or south changes latitude.

<div class="widget" data-widget="latlon-map"></div>

| Reading | How Carlito obtains it |
| --- | --- |
| Position | Converts the world's horizontal coordinates to latitude and longitude near Paris. |
| Heading | Calculates the compass direction from the body's forward axis. |
| Speed and odometer | Uses the component of body velocity along the forward axis. The odometer accumulates its magnitude over time. |
| Tractor wheel and ground speeds | Calculates wheel speed from mean rear-axle rotation and tyre radius; ground speed is the magnitude of longitudinal body velocity. |
| Tractor wheel slip | Calculates driving slip from the two speeds, using wheel speed as the reference. |
| Engine hours | Accumulates time with the key in Ignition. |
| Acceleration and yaw rate | Calculates acceleration from the change in body velocity; reads rotation rate from the physics simulation. |
| Impact | Detects large changes in velocity and retains a fading indication of their magnitude. |
| Drone GNSS | Counts visible sky rays, estimates HDOP and determines fix status. Position-dependent flight modes require a 3D fix. |

<details><summary>Model parameters and limitations</summary>

- The world is flat, with north along negative Z and east along positive X. Its origin is mapped to latitude 48.8566° and longitude 2.3522°. Ground vehicle position readings are unaffected by tunnels or other obstructions. No vehicle simulates actual satellite signals, pseudoranges, receiver clock corrections or dead reckoning.
- Drones cast 16 rays towards fixed directions in the sky. Obstacles reduce the satellite count and worsen the simulated HDOP, which is an approximation based on angular spread, not a full GNSS calculation. The fix state is determined by satellite count alone: 0 = no fix, 1–2 = time-only, 3 = 2D, 4 or more = 3D. Below four satellites, HDOP reports its maximum value of 10. LOITER and return-to-launch fall back to altitude hold when a 3D fix is lost. The shared latitude and longitude signals still report the true simulated position even with no fix; they are not the output of the drone's simulated receiver.
- The speedometer displays the magnitude of longitudinal body velocity rather than a wheel-based estimate. Sideways motion alone does not contribute to the reading or odometer. There is no deliberate speedometer over-reading. The odometer is unaffected by errors in tyre-size calibration or by wheelspin alone.
- Tractor wheel slip is limited to 0–100% and reported as zero during braking slip or when wheel speed is zero. The wheel and ground speed signals are unsigned.
- The reported accelerations are changes in world velocity projected onto the vehicle's axes, not the specific force measured by a physical accelerometer. A stationary vehicle therefore reads zero even on a slope; a freely falling body whose velocity changes under gravity would instead have a downward kinematic acceleration.
- The odometer and engine hour meter reset when the vehicle respawns.
- The impact detector uses the magnitude of the change in velocity per unit time, in any direction. A value of at least 25 m/s² (about 2.5 g) triggers an indication. The retained value decays by 40 m/s² per second unless a larger qualifying spike occurs. This is not a model of an airbag deployment algorithm.

See [simulation parameters](simulation.md#position-heading-and-distance).

</details>

## What you see in sloppyCAN

| Signal | Direction | Unit | What it shows |
| --- | --- | --- | --- |
| `lat`, `lon` | out | deg | Latitude and longitude around the Paris origin. |
| `posX`, `posZ` | out | m | Position in the simulator's horizontal coordinates. |
| `heading` | out | deg | Direction the nose points: 0 north, 90 east. |
| `speed` | out | m/s | Signed longitudinal body speed, negative when moving backwards. |
| `kmh` | out | km/h | Magnitude of longitudinal speed, for the speedometer. |
| `wheel_speed`, `ground_speed` | out | km/h | Rear-wheel-based speed and longitudinal ground speed (tractor). |
| `wheel_slip` | out | % | Driving slip relative to wheel speed (tractor). |
| `odo` | out | km | Accumulated longitudinal distance since the last spawn. |
| `engine_hours` | out | h | Time with the key in Ignition (truck and tractor). |
| `accLong`, `accLat` | out | m/s² | Kinematic acceleration along and across the vehicle. |
| `yaw` | out | rad/s | Rotation rate about the body's up axis. |
| `impact` | out | m/s² | Retained magnitude of an acceleration spike, fading with time. |
| `ground` | out | flag | Whether all wheels are in contact with the ground (wheeled vehicles supporting this signal). |
| `sats` | out | count | Visible satellite directions (drone, 0–16). |
| `fix_type` | out | enum | No fix, time-only, 2D or 3D (drone). |
| `hdop` | out | DOP | Estimated horizontal dilution of precision (drone). |

## Related

- [Electrical and electronic engineering basics](electronics-basics.md): how rotation and motion sensors work.
- [Mechanical engineering basics](mechanical-basics.md): velocity, acceleration and forces.
- [Slip and the grip curve](slip.md): the difference between wheel rotation and movement over the ground.
- [ABS, traction and stability control](driver-aids.md): how vehicle computers use motion measurements.
- [Implements and the PTO](implements.md): controlling work performed by agricultural machinery.
- [Electrical supply and instruments](auxiliary.md): instrument readings, warning lamps and engine hours.
- [Glossary](glossary.md).
