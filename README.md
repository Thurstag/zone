<p align="center">
    <img src=".github/images/logo.png" style="display: block; margin: auto" alt="Zone">
</p>

A single file library parsing `.ghost` files of Assetto Corsa.

`zone.py` is compatible with Python 3.3.5 (used by Assetto Corsa).

`zone.lua` is compatible with Lua 5.2.
`zone.bit = bit` will make it compatible with the interpreter used by Custom Shaders Patch.

## Usage

### Python

```python
import zone

if __name__ == '__main__':
    with open("ghosts/ks_mazda_mx5_nd_SM_267690.ghost", "rb") as stream:
        ghost = zone.parse(stream)

        print(f"Driver: {ghost.driver_name}")
        print(f"Track: {ghost.track_id}/{ghost.track_configuration_id}")
        print(f"Car: {ghost.car_id}")
        print(f"Lap time: {ghost.lap_time_ms}ms")
        print(f"Frames count: {len(ghost.frames)}, frame time: {ghost.frame_time_ms}ms")
        print("Frame 0:")
        print(f"\tcenter: {ghost.frames[0].car_center_position}")
        print(f"\tdirection: {ghost.frames[0].direction}")
        if ghost.metadata is not None:
            print("Metadata:")
            print(f"\tskin: {ghost.metadata.car_skin_id}")
            print(f"\ttyres (short): {ghost.metadata.car_tyres_short_name}")
            print(f"\ttyres (full): {ghost.metadata.car_tyres_full_name}")

        if ghost.car_telemetry is not None:
            print(f"Telemetry frames count: {len(ghost.car_telemetry.frames)}")
            print("Telemetry frame 0:")
            print(f"\tthrottle: {ghost.car_telemetry.frames[0].throttle}")
            print(f"\tbrake: {ghost.car_telemetry.frames[0].brake}")
            print(f"\tgear: {ghost.car_telemetry.frames[0].gear_index} ({ghost.car_telemetry.frames[0].gear_name})")
```

```
Driver: Thurst
Track: ek_myogi/downhill_real
Car: ks_mazda_mx5_nd
Lap time: 267690ms
Frames count: 2076, frame time: 129.00722891566264ms
Frame 0:
	center: [-2179.383544921875, 4.336601734161377, 27.93623161315918]
	direction: [0.8466788530349731, -0.014078023843467236, -0.5319179892539978]
Metadata:
	skin: 00_soul_red_metallic
	tyres (short): SM
	tyres (full): Semislicks (SM)
Telemetry frames count: 3583
Telemetry frame 0:
	throttle: 63
	brake: 0
	gear: 4 (3)
```

### Lua

```Lua
require "zone"

local function vector3_to_string(vector) return "[" .. string.format("%f", vector[1]) .. ", " .. string.format("%f", vector[2]) .. ", " .. string.format("%f", vector[3]) .. "]" end

local file = io.open("ghosts/ks_mazda_mx5_nd_SM_267690.ghost", "rb")
if file == nil then error("file not found") end

local ok, ghost = pcall(zone.parse, file)
file:close()

if not ok then error(ghost) end

print("Driver: " .. ghost.driver_name)
print("Track: " .. ghost.track_id .. "/" .. ghost.track_configuration_id)
print("Car: " .. ghost.car_id)
print("Lap time: " .. ghost.lap_time_ms .. "ms")
print("Frames count: " .. #ghost.frames .. ", frame time: " .. string.format("%f", ghost.frame_time_ms) .. "ms")
print("Frame 1:")
print("\tcenter: " .. vector3_to_string(ghost.frames[1].car_center_position))
print("\tdirection: " .. vector3_to_string(ghost.frames[1].direction))

if ghost.metadata ~= nil then
    print("Metadata:")
    print("\tskin: " .. ghost.metadata.car_skin_id)
    print("\ttyres (short): " .. ghost.metadata.car_tyres_short_name)
    print("\ttyres (full): " .. ghost.metadata.car_tyres_full_name)
end

if ghost.car_telemetry ~= nil then
    print("Telemetry frames count: " .. #ghost.car_telemetry.frames)
    print("Telemetry frame 1:")
    print("\tthrottle: " .. ghost.car_telemetry.frames[1].throttle)
    print("\tbrake: " .. ghost.car_telemetry.frames[1].brake)
    print("\tgear_index: " .. ghost.car_telemetry.frames[1].gear_index)
end
```

```
Driver: Thurst
Track: ek_myogi/downhill_real
Car: ks_mazda_mx5_nd
Lap time: 267690ms
Frames count: 2076, frame time: 129.007229ms
Frame 1:
	center: [-2179.383545, 4.336602, 27.936232]
	direction: [0.846679, -0.014078, -0.531918]
Metadata:
	skin: 00_soul_red_metallic
	tyres (short): SM
	tyres (full): Semislicks (SM)
Telemetry frames count: 3583
Telemetry frame 1:
	throttle: 63
	brake: 0
	gear_index: 4
```

## `.ghost` format

Some parts of the reverse-engineering are done by Gemini so non-verified data may not be true and the format is incomplete.

The byte order is little-endian and the file has the following layout:

|       Type       | Verified | Description                                                                   | Example                                                                                                                                  |
| :--------------: | :------: | ----------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
|     `uint32`     |    ✅    | Always `4`                                                                    |                                                                                                                                          |
|     `uint32`     |    ✅    | Always `1`                                                                    |                                                                                                                                          |
|     `uint32`     |    ✅    | Size in bytes of the next type                                                | `12`                                                                                                                                     |
|    `uint8[]`     |    ✅    | UTF-8 encoded string representing the driver's name                           | エウレカ (`0xe3, 0x82, 0xa8, 0xe3, 0x82, 0xa6, 0xe3, 0x83, 0xac, 0xe3, 0x82, 0xab`)                                                      |
|     `uint32`     |    ✅    | Size in bytes of the next type                                                | `14`                                                                                                                                     |
|    `uint8[]`     |    ✅    | UTF-8 encoded string representing the track's identifier                      | ek_happogahara (`0x65, 0x6b, 0x5f, 0x68, 0x61, 0x70, 0x70, 0x6f, 0x67, 0x61, 0x68, 0x61, 0x72, 0x61`)                                    |
|     `uint32`     |    ✅    | Size in bytes of the next type                                                | `13`                                                                                                                                     |
|    `uint8[]`     |    ✅    | UTF-8 encoded string representing the identifier of the track's configuration | outbound_real (`0x6f, 0x75, 0x74, 0x62, 0x6f, 0x75, 0x6e, 0x64, 0x5f, 0x72, 0x65, 0x61, 0x6c`)                                           |
|     `uint32`     |    ✅    | Size in bytes of the next type                                                | `19`                                                                                                                                     |
|    `uint8[]`     |    ✅    | UTF-8 encoded string representing the car's identifier                        | ddm_honda_s2000_ap1 (`0x64, 0x64, 0x6d, 0x5f, 0x68, 0x6f, 0x6e, 0x64, 0x61, 0x5f, 0x73, 0x32, 0x30, 0x30, 0x30, 0x5f, 0x61, 0x70, 0x31`) |
|     `uint32`     |    ✅    | Lap time in milliseconds                                                      | `294 197` (4m54.197s)                                                                                                                    |
|     `uint32`     |    ✅    | Number of evenly recorded frames                                              | `2 281`                                                                                                                                  |
|    `Frame[]`     |    ✅    | Array of frames containing information about the car at a moment              |                                                                                                                                          |
| `CspDataBlock[]` |    ❌    | Array of CSP data blocks (may be empty)                                       |                                                                                                                                          |

`Frame` has the following layout:

|   Type   | Verified | Description                               |
| :------: | :------: | ----------------------------------------- |
| `Matrix` |    ✅    | Car's center matrix                       |
| `Matrix` |    ✅    | Car's front left wheel matrix             |
| `Matrix` |    ✅    | Car's front right wheel matrix            |
| `Matrix` |    ✅    | Car's rear left wheel matrix              |
| `Matrix` |    ✅    | Car's rear right wheel matrix             |
| `Matrix` |    ✅    | Car's front left wheel suspension matrix  |
| `Matrix` |    ✅    | Car's front right wheel suspension matrix |
| `Matrix` |    ✅    | Car's rear left wheel suspension matrix   |
| `Matrix` |    ✅    | Car's rear right wheel suspension matrix  |

`Matrix` is 4x4 `Direct3D` world transform matrix and has the following layout:

|   Type    | Verified | Description                                                         |
| :-------: | :------: | ------------------------------------------------------------------- |
| `float32` |    ✅    | Rotation matrix's element at row 0 and column 0                     |
| `float32` |    ✅    | Rotation matrix's element at row 1 and column 0                     |
| `float32` |    ✅    | Rotation matrix's element at row 2 and column 0                     |
| `float32` |    ✅    | Always `0`                                                          |
| `float32` |    ✅    | Rotation matrix's element at row 0 and column 1                     |
| `float32` |    ✅    | Rotation matrix's element at row 1 and column 1                     |
| `float32` |    ✅    | Rotation matrix's element at row 2 and column 1                     |
| `float32` |    ✅    | Always `0`                                                          |
| `float32` |    ✅    | Rotation matrix's element at row 0 and column 2                     |
| `float32` |    ✅    | Rotation matrix's element at row 1 and column 2                     |
| `float32` |    ✅    | Rotation matrix's element at row 2 and column 2                     |
| `float32` |    ✅    | Always `0`                                                          |
| `float32` |    ✅    | Position on the X axis in the Assetto Corsa world coordinate system |
| `float32` |    ✅    | Position on the Y axis in the Assetto Corsa world coordinate system |
| `float32` |    ✅    | Position on the Z axis in the Assetto Corsa world coordinate system |
| `float32` |    ✅    | Always `1`                                                          |

`CspDataBlock` is either a `CspDataBlock1` or `CspDataBlock2` or `CspDataBlock3` or `CspDataBlock4` or `CspDataBlock5` or `CspDataBlock6`.

Some blocks contain compressed data (zlib deflate stream) **without header and Adler-32 checksum**.

`CspDataBlock1` has the following layout:

|    Type    | Verified | Description       |
| :--------: | :------: | ----------------- |
|  `uint8`   |    ✅    | Always `0`        |
|  `uint8`   |    ✅    | Always `1`        |
|  `uint8`   |    ✅    | Always `2`        |
|  `uint8`   |    ✅    | Always `3`        |
| `uint8[8]` |    ✅    | Always `.csp_ext` |
|  `uint8`   |    ✅    | Always `1`        |

`CspDataBlock2` has the following layout:

|    Type    | Verified | Description                                       |
| :--------: | :------: | ------------------------------------------------- |
|  `uint8`   |    ✅    | Always `0`                                        |
|  `uint8`   |    ✅    | Always `1`                                        |
|  `uint8`   |    ✅    | Always `2`                                        |
|  `uint8`   |    ✅    | Always `3`                                        |
| `uint8[8]` |    ✅    | Always `.csp_ext`                                 |
|  `uint8`   |    ✅    | Always `2`                                        |
|  `uint32`  |    ✅    | Size in bytes of the deflate stream               |
|  `uint32`  |    ✅    | Size in bytes of the uncompressed deflate stream  |
| `uint8[]`  |    ✅    | Deflate stream containing a `CspTelemetryFrame[]` |

`CspTelemetryFrame` has the following layout:

|   Type   | Verified | Description                                    |
| :------: | :------: | ---------------------------------------------- |
| `uint32` |    ❌    | Timestamp                                      |
| `uint8`  |    ✅    | Throttle                                       |
| `uint8`  |    ✅    | Brake                                          |
| `uint8`  |    ✅    | Gear (0=Reverse, 1=Neutral, 2=1st, 3=2nd, ...) |
| `uint8`  |    ✅    | Always `0`                                     |

`CspDataBlock3` has the following layout:

|    Type    | Verified | Description       |
| :--------: | :------: | ----------------- |
|  `uint8`   |    ✅    | Always `0`        |
|  `uint8`   |    ✅    | Always `1`        |
|  `uint8`   |    ✅    | Always `2`        |
|  `uint8`   |    ✅    | Always `3`        |
| `uint8[8]` |    ✅    | Always `.csp_ext` |
|  `uint8`   |    ✅    | Always `3`        |

`CspDataBlock4` has the following layout:

|    Type    | Verified | Description                                                        | Example                                                                                                                                                              |
| :--------: | :------: | ------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|  `uint8`   |    ✅    | Always `0`                                                         |                                                                                                                                                                      |
|  `uint8`   |    ✅    | Always `1`                                                         |                                                                                                                                                                      |
|  `uint8`   |    ✅    | Always `2`                                                         |                                                                                                                                                                      |
|  `uint8`   |    ✅    | Always `3`                                                         |                                                                                                                                                                      |
| `uint8[8]` |    ✅    | Always `.csp_ext`                                                  |                                                                                                                                                                      |
|  `uint8`   |    ✅    | Always `4`                                                         |                                                                                                                                                                      |
| `uint8[5]` |    ❌    | Unknown                                                            |                                                                                                                                                                      |
|  `uint8`   |    ✅    | Size in bytes of the next type                                     |                                                                                                                                                                      |
| `uint8[]`  |    ✅    | UTF-8 encoded string representing the car's identifier             | ddm_honda_s2000_ap1 (`0x64, 0x64, 0x6d, 0x5f, 0x68, 0x6f, 0x6e, 0x64, 0x61, 0x5f, 0x73, 0x32, 0x30, 0x30, 0x30, 0x5f, 0x61, 0x70, 0x31`)                             |
|  `uint8`   |    ✅    | Size in bytes of the next type                                     |                                                                                                                                                                      |
| `uint8[]`  |    ✅    | UTF-8 encoded string representing the identifier of the car's skin | 01_silverstone_metallic (`0x30, 0x31, 0x5f, 0x73, 0x69, 0x6c, 0x76, 0x65, 0x72, 0x73, 0x74, 0x6f, 0x6e, 0x65, 0x5f, 0x6d, 0x65, 0x74, 0x61, 0x6c, 0x6c, 0x69, 0x63`) |
|  `uint8`   |    ✅    | Size in bytes of the next type                                     |                                                                                                                                                                      |
| `uint8[]`  |    ✅    | UTF-8 encoded string representing the driver's name                | エウレカ (`0xe3, 0x82, 0xa8, 0xe3, 0x82, 0xa6, 0xe3, 0x83, 0xac, 0xe3, 0x82, 0xab`)                                                                                  |
|  `uint8`   |    ✅    | Size in bytes of the next type                                     |                                                                                                                                                                      |
| `uint8[]`  |    ✅    | UTF-8 encoded string representing the short name of the tyres      | ST (`0x53, 0x54`)                                                                                                                                                    |
|  `uint8`   |    ✅    | Size in bytes of the next type                                     |                                                                                                                                                                      |
| `uint8[]`  |    ✅    | UTF-8 encoded string representing the full name of the tyres       | OEM (ST) (`0x4f, 0x45, 0x4d, 0x20, 0x28, 0x53, 0x54, 0x29`)                                                                                                          |

`CspDataBlock5` has the following layout:

|    Type    | Verified | Description       |
| :--------: | :------: | ----------------- |
|  `uint8`   |    ✅    | Always `0`        |
|  `uint8`   |    ✅    | Always `1`        |
|  `uint8`   |    ✅    | Always `2`        |
|  `uint8`   |    ✅    | Always `3`        |
| `uint8[8]` |    ✅    | Always `.csp_ext` |
|  `uint8`   |    ✅    | Always `5`        |

`CspDataBlock6` has the following layout:

|    Type    | Verified | Description       |
| :--------: | :------: | ----------------- |
|  `uint8`   |    ✅    | Always `0`        |
|  `uint8`   |    ✅    | Always `1`        |
|  `uint8`   |    ✅    | Always `2`        |
|  `uint8`   |    ✅    | Always `3`        |
| `uint8[8]` |    ✅    | Always `.csp_ext` |
|  `uint8`   |    ✅    | Always `6`        |
