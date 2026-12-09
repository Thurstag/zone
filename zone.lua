-- Copyright 2026-2026 Zone contributors
-- Licensed under Apache License 2.0 or any later version
-- Refer to the LICENSE file included.

---@class Zlib
---@field inflate fun(compressed: string): string

---@class Zone
---@field zlib Zlib
---@diagnostic disable-next-line lowercase-global
zone = { bit = bit32, zlib = { inflate = function (_) error("zlib is not set") end } }

---@alias Vector3 number[]
---@alias VectorN number[]

---@class _Readable
---@field read fun(self: Readable, bytes: integer): string Read a string with up to this number of bytes, returning nil on end. If number is zero, it reads nothing and returns an empty string, or nil on end.

---@alias Readable file*|_Readable

zone.X_COORDINATE = 13
zone.Y_COORDINATE = 14
zone.Z_COORDINATE = 15

zone.ROTATION_MATRIX_0_0 = 1
zone.ROTATION_MATRIX_0_1 = 5
zone.ROTATION_MATRIX_0_2 = 9
zone.ROTATION_MATRIX_1_0 = 2
zone.ROTATION_MATRIX_1_1 = 6
zone.ROTATION_MATRIX_1_2 = 10
zone.ROTATION_MATRIX_2_0 = 3
zone.ROTATION_MATRIX_2_1 = 7
zone.ROTATION_MATRIX_2_2 = 11

---@param v VectorN
---@return number
local function norm(v)
    local result = 0
    for _, c in pairs(v) do
        result = result + c * c
    end
    return math.sqrt(result)
end

---@param a VectorN
---@param b VectorN
---@return VectorN
local function minus_component_wise(a, b)
    local result = { }
    for i = 1, math.max(#a, #b), 1 do
        result[i] = a[i] - b[i]
    end
    return result
end

---@alias Matrix4x4 number[]

---@param transform_matrix Matrix4x4
---@return number @ X
---@return number @ Y
---@return number @ Z
function zone.position_of(transform_matrix)
    return transform_matrix[zone.X_COORDINATE], transform_matrix[zone.Y_COORDINATE], transform_matrix[zone.Z_COORDINATE]
end

---@param transform_matrix Matrix4x4
---@return number @ X
---@return number @ Y
---@return number @ Z
function zone.side_vector_of(transform_matrix)
    return transform_matrix[zone.ROTATION_MATRIX_0_0], transform_matrix[zone.ROTATION_MATRIX_1_0], transform_matrix[zone.ROTATION_MATRIX_2_0]
end

---@param transform_matrix Matrix4x4
---@return number @ X
---@return number @ Y
---@return number @ Z
function zone.up_vector_of(transform_matrix)
    return transform_matrix[zone.ROTATION_MATRIX_0_1], transform_matrix[zone.ROTATION_MATRIX_1_1], transform_matrix[zone.ROTATION_MATRIX_2_1]
end

---@param transform_matrix Matrix4x4
---@return number @ X
---@return number @ Y
---@return number @ Z
function zone.look_vector_of(transform_matrix)
    return transform_matrix[zone.ROTATION_MATRIX_0_2], transform_matrix[zone.ROTATION_MATRIX_1_2], transform_matrix[zone.ROTATION_MATRIX_2_2]
end

--- Object containing information about the car at a moment during the lap in the .ghost file.
--- A transform matrix is 4x4 matrix stored in a list of 16 floats (row-major order). The matrix contains the following information:
--- ```
---     | M_00 , M_01 , M_02 , 0 |
---     | M_04 , M_05 , M_06 , 0 |
---     | M_08 , M_09 , M_10 , 0 |
---     | Pos_X, Pos_Y, Pos_Z, 1 |
--- ```
--- It contains a rotation matrix with the following elements:
--- ```
---     | M_00, M_04, M_08 |
---     | M_01, M_05, M_09 |
---     | M_02, M_06, M_10 |
--- ```
---
--- Positions are in the same coordinate system as the 3D vector returned by `ac.getCarState(...).position`.
---@class zone.GhostFrame
---@field car_center_transform_matrix Matrix4x4 @ Matrix containing information about the center of the car.
---@field front_left_wheel_transform_matrix Matrix4x4 @ Matrix containing information about the front left wheel.
---@field front_right_wheel_transform_matrix Matrix4x4 @ Matrix containing information about the front right wheel.
---@field rear_left_wheel_transform_matrix Matrix4x4 @ Matrix containing information about the rear left wheel.
---@field rear_right_wheel_transform_matrix Matrix4x4 @ Matrix containing information about the rear right wheel.
---@field front_left_suspension_transform_matrix Matrix4x4 @ Matrix containing information about the front left suspension.
---@field front_right_suspension_transform_matrix Matrix4x4 @ Matrix containing information about the front right suspension.
---@field rear_left_suspension_transform_matrix Matrix4x4 @ Matrix containing information about the rear left suspension.
---@field rear_right_suspension_transform_matrix Matrix4x4 @ Matrix containing information about the rear right suspension.
---@field car_center_position Vector3 @ The position of the car's center.
---@field front_left_wheel_position Vector3 @ The position of the car's front left wheel.
---@field front_right_wheel_position Vector3 @ The position of the car's front right wheel.
---@field rear_left_wheel_position Vector3 @ The position of the car's rear left wheel.
---@field rear_right_wheel_position Vector3 @ The position of the car's rear right wheel.
---@field direction Vector3 @ The 3D unit vector representing where the car is going.

---@class zone.GhostFrameMetaTable : zone.GhostFrame
local GhostFrameMetaTable = {
    ---@param self zone.GhostFrame
    ---@return Vector3
    car_center_position = function(self)
        return { zone.position_of(self.car_center_transform_matrix) }
    end,
    ---@param self zone.GhostFrame
    ---@return Vector3
    front_left_wheel_position = function (self)
        return { zone.position_of(self.front_left_wheel_transform_matrix) }
    end,
    ---@param self zone.GhostFrame
    ---@return Vector3
    front_right_wheel_position = function (self)
        return { zone.position_of(self.front_right_wheel_transform_matrix) }
    end,
    ---@param self zone.GhostFrame
    ---@return Vector3
    rear_left_wheel_position = function (self)
        return { zone.position_of(self.rear_left_wheel_transform_matrix) }
    end,
    ---@param self zone.GhostFrame
    ---@return Vector3
    rear_right_wheel_position = function (self)
        return { zone.position_of(self.rear_right_wheel_transform_matrix) }
    end,
    ---@param self zone.GhostFrame
    ---@return Vector3
    direction = function(self)
        return { zone.look_vector_of(self.car_center_transform_matrix) }
    end
}
function GhostFrameMetaTable.__index(self, key)
    if key == "car_center_position" then
        return GhostFrameMetaTable.car_center_position(self)
    elseif key == "direction" then
        return GhostFrameMetaTable.direction(self)
    elseif key == "front_left_wheel_position" then
        return GhostFrameMetaTable.front_left_wheel_position(self)
    elseif key == "front_right_wheel_position" then
        return GhostFrameMetaTable.front_right_wheel_position(self)
    elseif key == "rear_left_wheel_position" then
        return GhostFrameMetaTable.rear_left_wheel_position(self)
    elseif key == "rear_right_wheel_position" then
        return GhostFrameMetaTable.rear_right_wheel_position(self)
    else
        return GhostFrameMetaTable[key]
    end
end

---@param car_center_transform_matrix Matrix4x4
---@param front_left_wheel_transform_matrix Matrix4x4
---@param front_right_wheel_transform_matrix Matrix4x4
---@param rear_left_wheel_transform_matrix Matrix4x4
---@param rear_right_wheel_transform_matrix Matrix4x4
---@param front_left_suspension_transform_matrix Matrix4x4
---@param front_right_suspension_transform_matrix Matrix4x4
---@param rear_left_suspension_transform_matrix Matrix4x4
---@param rear_right_suspension_transform_matrix Matrix4x4
---@return zone.GhostFrame
function zone.GhostFrame(car_center_transform_matrix,
                         front_left_wheel_transform_matrix, front_right_wheel_transform_matrix,
                         rear_left_wheel_transform_matrix, rear_right_wheel_transform_matrix,
                         front_left_suspension_transform_matrix, front_right_suspension_transform_matrix,
                         rear_left_suspension_transform_matrix, rear_right_suspension_transform_matrix)
    return setmetatable({
        car_center_transform_matrix = car_center_transform_matrix,
        front_left_wheel_transform_matrix = front_left_wheel_transform_matrix,
        front_right_wheel_transform_matrix = front_right_wheel_transform_matrix,
        rear_left_wheel_transform_matrix = rear_left_wheel_transform_matrix,
        rear_right_wheel_transform_matrix = rear_right_wheel_transform_matrix,
        front_left_suspension_transform_matrix = front_left_suspension_transform_matrix,
        front_right_suspension_transform_matrix = front_right_suspension_transform_matrix,
        rear_left_suspension_transform_matrix = rear_left_suspension_transform_matrix,
        rear_right_suspension_transform_matrix = rear_right_suspension_transform_matrix
    }, GhostFrameMetaTable)
end

---@class zone.GhostMetaTable : zone.Ghost
local GhostMetaTable = {
    ---@param self zone.Ghost
    ---@return number
    frame_time_ms = function(self)
        return self.lap_time_ms / (#self.frames - 1)
    end,
    car_center_distance_from_start_at = function (self, frame_index)
        if #self._car_center_distance_from_start_by_frame == 0 then
            for index, frame in ipairs(self.frames) do
                if index == 1 then
                    self._car_center_distance_from_start_by_frame[1] = 0.0
                    goto continue
                end

                local previous_frame = self.frames[index - 1]
                self._car_center_distance_from_start_by_frame[index] = self._car_center_distance_from_start_by_frame[index - 1] + norm(minus_component_wise(frame.car_center_position, previous_frame.car_center_position))

                ::continue::
            end
        end

        return self._car_center_distance_from_start_by_frame[frame_index]
    end
}
function GhostMetaTable.__index(self, key)
    if key == "frame_time_ms" then
        return GhostMetaTable.frame_time_ms(self)
    else
        return GhostMetaTable[key]
    end
end

--- Object containing information about the car's telemetry at a moment during the lap in the .ghost file.
---@class zone.CspCarTelemetryFrame
---@field throttle integer @ How much the throttle is pressed, between 0 and 255.
---@field brake integer @ How much the brake is pressed, between 0 and 255.
---@field gear_index integer @ The index of the gear (0=Reverse, 1=Neutral, 2=1st, 3=2nd, ...).

--- Object containing telemetry information stored by CSP
---@class zone.CspCarTelemetry
---@field frames zone.CspCarTelemetryFrame[]  @ A list of recorded moments during the lap.

--- Object containing metadata stored by CSP
---@class zone.CspMetadata
---@field car_skin_id string @ The identifier of the car's skin.
---@field car_tyres_short_name string @ The short name of the car's tyres.
---@field car_tyres_full_name string @ The full name of the car's tyres.

--- Object containing information stored in the .ghost file.
---@class zone.Ghost
---@field _car_center_distance_from_start_by_frame number[]
---@field driver_name string @ The driver's name.
---@field track_id string @ The track's identifier.
---@field track_configuration_id string @ The identifier of the track's configuration.
---@field car_id string @ The car's identifier.
---@field lap_time_ms integer @ Lap time in milliseconds.
---@field frames zone.GhostFrame[] @ A list of evenly recorded moments during the lap.
---@field metadata zone.CspMetadata? @ The metadata stored by CSP since 0.3.0, nil otherwise
---@field car_telemetry zone.CspCarTelemetry? @ The car telemetry stored by CSP since 0.3.0, nil otherwise
---@field frame_time_ms integer @ The time in milliseconds between two frames.
---@field car_center_distance_from_start_at fun(self: zone.Ghost, frame_index: integer): number @ Return the distance (not the straight-line distance) between the car's center at the given frame and the car's center at the start.

---@param driver_name string
---@param track_id string
---@param track_configuration_id string
---@param car_id string
---@param lap_time_ms integer
---@param frames zone.GhostFrame[]
---@param metadata zone.CspMetadata?
---@param car_telemetry zone.CspCarTelemetry?
---@return zone.Ghost
function zone.Ghost(driver_name, track_id, track_configuration_id, car_id, lap_time_ms, frames, metadata, car_telemetry)
    return setmetatable({
        driver_name = driver_name,
        track_id = track_id,
        track_configuration_id = track_configuration_id,
        car_id = car_id,
        lap_time_ms = lap_time_ms,
        frames = frames,
        metadata = metadata,
        car_telemetry = car_telemetry,

        _car_center_distance_from_start_by_frame = {}
    }, GhostMetaTable)
end

---@param readable Readable
---@return integer
local function unpack_int(readable)
    local bytes = readable:read(4)

    return zone.bit.bor(bytes:byte(1), zone.bit.lshift(bytes:byte(2), 8),
        zone.bit.lshift(bytes:byte(3), 16), zone.bit.lshift(bytes:byte(4), 24))
end

---@param readable Readable
---@return integer
local function unpack_byte(readable)
    return readable:read(1):byte(1)
end

local INT32_SIZE = 0
local INT8_SIZE = 1

---@param readable Readable
---@param size_type? `INT32_SIZE`|`INT8_SIZE`
---@return string
local function unpack_string(readable, size_type)
    size_type = size_type or INT32_SIZE

    local size = -1
    if size_type == INT32_SIZE then
        size = unpack_int(readable)
    else
        size = unpack_byte(readable)
    end

    return readable:read(size)
end

---@param readable Readable
---@return number
local function unpack_float(readable)
    local bytes = readable:read(4)

    -- Based on convert_from["single"] from LuaAssemblyTools/etc/ChunkSpy.lua
    local sign = 1
    local mantissa = bytes:byte(3) % 128
    for i = 2, 1, -1 do mantissa = mantissa * 256 + bytes:byte(i) end
    if bytes:byte(4) > 127 then sign = -1 end
    local exponent = (bytes:byte(4) % 128) * 2 +
        math.floor(bytes:byte(3) / 128)
    if exponent == 0 then return 0 end
    mantissa = (math.ldexp(mantissa, -23) + 1) * sign
    return math.ldexp(mantissa, exponent - 127)
end

---@param readable Readable
---@return Matrix4x4
local function unpack_4x4_matrix(readable)
    return {
        unpack_float(readable), unpack_float(readable), unpack_float(readable), unpack_float(readable),
        unpack_float(readable), unpack_float(readable), unpack_float(readable), unpack_float(readable),
        unpack_float(readable), unpack_float(readable), unpack_float(readable), unpack_float(readable),
        unpack_float(readable), unpack_float(readable), unpack_float(readable), unpack_float(readable)
    }
end

---@class zone.ReadableScanner
---@field _readable Readable
---@field _first_byte_to_read string?
---@field read_one fun(self: zone.ReadableScanner): string
---@field find fun(self: zone.ReadableScanner, ...): boolean

---@class zone.ReadableScannerMetaTable : zone.ReadableScanner
local ReadableScannerMetaTable = {
    read_one = function(self)
        local first_byte = self._first_byte_to_read
        if first_byte ~= nil then
            self._first_byte_to_read = nil
            return first_byte
        end

        return self._readable:read(1)
    end,
    find = function(self, ...)
        local expected = { ... }

        while true do
            for i = 1, #expected, 1 do
                local bytes = self:read_one()

                if bytes == nil then
                    return false
                end

                local byte = bytes:byte(1)

                if byte ~= expected[i] then
                    -- Keep the last different byte because it can be the start of the expected sequence
                    if i ~= 1 then
                        self._first_byte_to_read = bytes
                    else
                        self._first_byte_to_read = nil
                    end
                    break
                end

                if i == #expected then
                    return true
                end
            end
        end
    end
}
ReadableScannerMetaTable.__index = ReadableScannerMetaTable

---@param readable Readable
---@return zone.ReadableScanner
local function ReadableScanner(readable)
    return setmetatable({
        _readable = readable,
        _first_byte_to_read = nil,
    }, ReadableScannerMetaTable)
end

---@param readable Readable
---@return zone.CspMetadata
local function unpack_csp_data_block_4(readable)
    local metadata = {}

    local unknown = readable:read(5)
    local car_id = unpack_string(readable, INT8_SIZE)
    metadata.car_skin_id = unpack_string(readable, INT8_SIZE)
    local driver_name = unpack_string(readable, INT8_SIZE)
    metadata.car_tyres_short_name = unpack_string(readable, INT8_SIZE)
    metadata.car_tyres_full_name = unpack_string(readable, INT8_SIZE)

    return metadata
end

---@param readable Readable
---@return zone.CspCarTelemetryFrame[]
local function unpack_csp_data_block_2(readable)
    local compressed_size = unpack_int(readable)
    local uncompressed_size = unpack_int(readable)

    local compressed = readable:read(compressed_size)
    local uncompressed = zone.zlib.inflate(compressed)

    if #uncompressed ~= uncompressed_size then
        return {}
    end

    local readable_uncompressed = {
        index = 1,
        read = function(self, size)
            local bytes = uncompressed:sub(self.index, self.index + size - 1)
            if bytes == nil then
                return bytes
            end

            self.index = self.index + size
            return bytes
        end
    }

    local frames = {}
    local previous_frame = nil

    while readable_uncompressed.index < uncompressed_size do
        local timestamp = unpack_int(readable_uncompressed)
        local throttle = unpack_byte(readable_uncompressed)
        local brake = unpack_byte(readable_uncompressed)
        local gear_index = unpack_byte(readable_uncompressed)
        local padding = unpack_byte(readable_uncompressed)

        local frame = {
            timestamp = timestamp,
            throttle = throttle,
            brake = brake,
            gear_index = gear_index
        }

        -- Skip frames without timestamp and the first ones containing the same timestamp
        if previous_frame ~= nil and timestamp ~= 0 and timestamp ~= previous_frame.timestamp then
            if #frames == 0 then
                frames[1] = previous_frame
            end

            frames[#frames + 1] = frame
        end

        previous_frame = frame
    end

    return frames
end

---@class zone.GhostParser5
---@field _readable Readable
---@field driver_name string
---@field track_id string
---@field track_configuration_id string
---@field car_id string
---@field lap_time_ms integer
---@field frames zone.GhostFrame[]
---@field parse fun(self: zone.GhostParser5): zone.Ghost @ Parse the CSP data blocks and return all the parsed information

---@class zone.GhostParser5MetaTable : zone.GhostParser5
local GhostParser5MetaTable = {
    parse = function(self)
        local readable = self._readable
        self._readable = nil

        local metadata = nil
        local car_telemetry = nil

        -- Search CSP data blocks starting with "0x00 0x01 0x02 0x03 . c s p _ e x t"
        while ReadableScanner(readable):find(0x00, 0x01, 0x02, 0x03, 0x2e, 0x63, 0x73, 0x70, 0x5f, 0x65, 0x78, 0x74) do
            local id = unpack_byte(readable)

            if id == 0x04 then
                metadata = unpack_csp_data_block_4(readable)
            elseif id == 0x02 then
                local frames = unpack_csp_data_block_2(readable)
                if #frames ~= 0 then
                    car_telemetry = { frames = frames }
                end
            end
        end

        return zone.Ghost(self.driver_name, self.track_id, self.track_configuration_id, self.car_id, self.lap_time_ms,
            self.frames, metadata, car_telemetry)
    end
}
GhostParser5MetaTable.__index = GhostParser5MetaTable

---@param readable Readable
---@param driver_name string
---@param track_id string
---@param track_configuration_id string
---@param car_id string
---@param lap_time_ms integer
---@param frames zone.GhostFrame[]
---@return zone.GhostParser5
local function GhostParser5(readable, driver_name, track_id, track_configuration_id, car_id, lap_time_ms, frames)
    return setmetatable({
        _readable = readable,
        driver_name = driver_name,
        track_id = track_id,
        track_configuration_id = track_configuration_id,
        car_id = car_id,
        lap_time_ms = lap_time_ms,
        frames = frames
    }, GhostParser5MetaTable)
end

---@class zone.GhostParser4
---@field _readable Readable
---@field driver_name string
---@field track_id string
---@field track_configuration_id string
---@field car_id string
---@field lap_time_ms integer
---@field parse fun(self: zone.GhostParser4): zone.GhostFrame[], zone.GhostParser5 @ Parse the frames and return them with the parser to continue parsing.

---@class zone.GhostParser4MetaTable : zone.GhostParser4
local GhostParser4MetaTable = {
    parse = function(self)
        local readable = self._readable
        self._readable = nil
        local frames_count = unpack_int(readable)
        local frames = {}

        for index = 1, frames_count, 1 do
            local car_center_transform_matrix = unpack_4x4_matrix(readable)
            local front_left_wheel_transform_matrix = unpack_4x4_matrix(readable)
            local front_right_wheel_transform_matrix = unpack_4x4_matrix(readable)
            local rear_left_wheel_transform_matrix = unpack_4x4_matrix(readable)
            local rear_right_wheel_transform_matrix = unpack_4x4_matrix(readable)
            local front_left_suspension_transform_matrix = unpack_4x4_matrix(readable)
            local front_right_suspension_transform_matrix = unpack_4x4_matrix(readable)
            local rear_left_suspension_transform_matrix = unpack_4x4_matrix(readable)
            local rear_right_suspension_transform_matrix = unpack_4x4_matrix(readable)

            frames[index] = zone.GhostFrame(car_center_transform_matrix,
                front_left_wheel_transform_matrix, front_right_wheel_transform_matrix,
                rear_left_wheel_transform_matrix, rear_right_wheel_transform_matrix,
                front_left_suspension_transform_matrix, front_right_suspension_transform_matrix,
                rear_left_suspension_transform_matrix, rear_right_suspension_transform_matrix)
        end

        return frames,
            GhostParser5(readable, self.driver_name, self.track_id, self.track_configuration_id, self.car_id, self.lap_time_ms, frames)
    end
}
GhostParser4MetaTable.__index = GhostParser4MetaTable

---@param readable Readable
---@param driver_name string
---@param track_id string
---@param track_configuration_id string
---@param car_id string
---@param lap_time_ms integer
---@return zone.GhostParser4
local function GhostParser4(readable, driver_name, track_id, track_configuration_id, car_id, lap_time_ms)
    return setmetatable({
        _readable = readable,
        driver_name = driver_name,
        track_id = track_id,
        track_configuration_id = track_configuration_id,
        car_id = car_id,
        lap_time_ms = lap_time_ms
    }, GhostParser4MetaTable)
end

---@class zone.GhostParser3
---@field _readable Readable
---@field driver_name string
---@field track_id string
---@field track_configuration_id string
---@field car_id string
---@field parse fun(self: zone.GhostParser3): integer, zone.GhostParser4 @ Parse the lap time in milliseconds and return it with the parser to continue parsing.

---@class zone.zone.GhostParser3MetaTable : zone.GhostParser3
local GhostParser3MetaTable = {
    parse = function(self)
        local readable = self._readable
        self._readable = nil

        local lap_time_ms = unpack_int(readable)
        return lap_time_ms,
            GhostParser4(readable, self.driver_name, self.track_id, self.track_configuration_id, self.car_id, lap_time_ms)
    end
}
GhostParser3MetaTable.__index = GhostParser3MetaTable

---@param readable Readable
---@param driver_name string
---@param track_id string
---@param track_configuration_id string
---@param car_id string
---@return zone.GhostParser3
local function GhostParser3(readable, driver_name, track_id, track_configuration_id, car_id)
    return setmetatable({
        _readable = readable,
        driver_name = driver_name,
        track_id = track_id,
        track_configuration_id = track_configuration_id,
        car_id = car_id
    }, GhostParser3MetaTable)
end

---@class zone.GhostParser2
---@field _readable Readable
---@field driver_name string
---@field track_id string
---@field track_configuration_id string
---@field parse fun(self: zone.GhostParser2): integer, zone.GhostParser3 @ Parse the car's identifier and return it with the parser to continue parsing.

---@class zone.GhostParser2MetaTable : zone.GhostParser2
local GhostParser2MetaTable = {
    parse = function(self)
        local readable = self._readable
        self._readable = nil

        local car_id = unpack_string(readable)

        return car_id, GhostParser3(readable, self.driver_name, self.track_id, self.track_configuration_id, car_id)
    end
}
GhostParser2MetaTable.__index = GhostParser2MetaTable

---@param readable Readable
---@param driver_name string
---@param track_id string
---@param track_configuration_id string
---@return zone.GhostParser2
local function GhostParser2(readable, driver_name, track_id, track_configuration_id)
    return setmetatable({
        _readable = readable,
        driver_name = driver_name,
        track_id = track_id,
        track_configuration_id = track_configuration_id
    }, GhostParser2MetaTable)
end

---@class zone.GhostParser1
---@field _readable Readable
---@field driver_name string
---@field track_id string
---@field parse fun(self: zone.GhostParser1): integer, zone.GhostParser2 @ Parse the identifier of the track's configuration and return it with the parser to continue parsing.

---@class zone.GhostParser1MetaTable : zone.GhostParser1
local GhostParser1MetaTable = {
    parse = function(self)
        local readable = self._readable
        self._readable = nil

        local track_configuration_id = unpack_string(readable)

        return track_configuration_id, GhostParser2(readable, self.driver_name, self.track_id, track_configuration_id)
    end
}
GhostParser1MetaTable.__index = GhostParser1MetaTable

---@param readable Readable
---@param driver_name string
---@param track_id string
---@return zone.GhostParser1
local function GhostParser1(readable, driver_name, track_id)
    return setmetatable({
        _readable = readable,
        driver_name = driver_name,
        track_id = track_id
    }, GhostParser1MetaTable)
end

---@class zone.GhostParser0
---@field _readable Readable
---@field driver_name string
---@field parse fun(self: zone.GhostParser0): integer, zone.GhostParser1 @ Parse the track's identifier and return it with the parser to continue parsing.

---@class zone.GhostParser0MetaTable : zone.GhostParser0
local GhostParser0MetaTable = {
    parse = function(self)
        local readable = self._readable
        self._readable = nil

        local track_id = unpack_string(readable)

        return track_id, GhostParser1(readable, self.driver_name, track_id)
    end
}
GhostParser0MetaTable.__index = GhostParser0MetaTable

---@param readable Readable
---@param driver_name string
---@return zone.GhostParser0
local function GhostParser0(readable, driver_name)
    return setmetatable({
        _readable = readable,
        driver_name = driver_name
    }, GhostParser0MetaTable)
end

--- A parser of .ghost file from a Readable.
---
--- Do not call ``parse`` more than once on the same parser object and use the returned one.
---@class zone.GhostParser
---@field _readable Readable
---@field parse fun(self: zone.GhostParser): string, zone.GhostParser0 @ Parse the driver's name and return it with the parser to continue parsing.

---@class zone.GhostParserMetaTable: zone.GhostParser
local GhostParserMetaTable = {
    parse = function(self)
        local readable = self._readable
        self._readable = nil

        local unknown0 = unpack_int(readable)
        local unknown1 = unpack_int(readable)

        local driver_name = unpack_string(readable)

        return driver_name, GhostParser0(readable, driver_name)
    end
}
GhostParserMetaTable.__index = GhostParserMetaTable

---@param readable Readable
---@return zone.GhostParser
function zone.GhostParser(readable)
    return setmetatable({ _readable = readable }, GhostParserMetaTable)
end

--- Parse the .ghost file
---@param readable Readable .ghost file or an object containing its binary content
---@return zone.Ghost The parsed information stored in the given argument
function zone.parse(readable)
    return table.pack(table.pack(table.pack(table.pack(table.pack(table.pack(zone.GhostParser(readable):parse())[2]:parse())[2]:parse())[2]:parse())[2]:parse())[2]:parse())[2]:parse()
end

---@diagnostic disable

zone.zlib = (function ()
    -- Source: https://codeberg.org/zerkman/zzlib/src/commit/9c39321fb217e271377d3774f9d947530a9fb396
    -- Modifications: The zlib header and checksum verifications are removed

    -- zzlib - zlib decompression in Lua - Implementation-independent code

    -- Copyright (c) 2016-2026 Francois Galea <fgalea at free.fr>
    -- This program is free software. It comes without any warranty, to
    -- the extent permitted by applicable law. You can redistribute it
    -- and/or modify it under the terms of the Do What The Fuck You Want
    -- To Public License, Version 2, as published by Sam Hocevar. See
    -- the COPYING file or http://www.wtfpl.net/ for more details.


    local unpack = table.unpack or unpack
    local infl = (function ()

        -- zzlib-bit32 - zlib decompression in Lua - version using bit/bit32 libraries

        -- Copyright (c) 2016-2026 Francois Galea <fgalea at free.fr>
        -- This program is free software. It comes without any warranty, to
        -- the extent permitted by applicable law. You can redistribute it
        -- and/or modify it under the terms of the Do What The Fuck You Want
        -- To Public License, Version 2, as published by Sam Hocevar. See
        -- the COPYING file or http://www.wtfpl.net/ for more details.


        local inflate = {}

        local bit = bit32 or bit

        inflate.band = bit.band
        inflate.rshift = bit.rshift

        function inflate.bitstream_init(file)
          local bs = {
            file = file,  -- the open file handle
            buf = nil,    -- character buffer
            len = nil,    -- length of character buffer
            pos = 1,      -- position in char buffer, next to be read
            b = 0,        -- bit buffer
            n = 0,        -- number of bits in buffer
          }
          -- get rid of n first bits
          function bs:flushb(n)
            self.n = self.n - n
            self.b = bit.rshift(self.b,n)
          end
          -- returns the next byte from the stream, excluding any half-read bytes
          function bs:next_byte()
            if self.pos > self.len then
              self.buf = self.file:read(4096)
              self.len = self.buf:len()
              self.pos = 1
            end
            local pos = self.pos
            self.pos = pos + 1
            return self.buf:byte(pos)
          end
          -- peek a number of n bits from stream
          function bs:peekb(n)
            while self.n < n do
              self.b = self.b + bit.lshift(self:next_byte(),self.n)
              self.n = self.n + 8
            end
            return bit.band(self.b,bit.lshift(1,n)-1)
          end
          -- get a number of n bits from stream
          function bs:getb(n)
            local ret = bs:peekb(n)
            self.n = self.n - n
            self.b = bit.rshift(self.b,n)
            return ret
          end
          -- get next variable-size of maximum size=n element from stream, according to Huffman table
          function bs:getv(hufftable,n)
            local e = hufftable[bs:peekb(n)]
            local len = bit.band(e,15)
            local ret = bit.rshift(e,4)
            self.n = self.n - len
            self.b = bit.rshift(self.b,len)
            return ret
          end
          function bs:close()
            if self.file then
              self.file:close()
            end
          end
          if type(file) == "string" then
            bs.file = nil
            bs.buf = file
          else
            bs.buf = file:read(4096)
          end
          bs.len = bs.buf:len()
          return bs
        end

        local function hufftable_create(depths)
          local nvalues = #depths
          local nbits = 1
          local bl_count = {}
          local next_code = {}
          for i=1,nvalues do
            local d = depths[i]
            if d > nbits then
              nbits = d
            end
            bl_count[d] = (bl_count[d] or 0) + 1
          end
          local table = {}
          local code = 0
          bl_count[0] = 0
          for i=1,nbits do
            code = (code + (bl_count[i-1] or 0)) * 2
            next_code[i] = code
          end
          for i=1,nvalues do
            local len = depths[i] or 0
            if len > 0 then
              local e = (i-1)*16 + len
              local code = next_code[len]
              local rcode = 0
              for j=1,len do
                rcode = rcode + bit.lshift(bit.band(1,bit.rshift(code,j-1)),len-j)
              end
              for j=0,2^nbits-1,2^len do
                table[j+rcode] = e
              end
              next_code[len] = next_code[len] + 1
            end
          end
          return table,nbits
        end

        local function block_loop(out,bs,nlit,ndist,littable,disttable)
          local lit
          repeat
            lit = bs:getv(littable,nlit)
            if lit < 256 then
              table.insert(out,lit)
            elseif lit > 256 then
              local nbits = 0
              local size = 3
              local dist = 1
              if lit < 265 then
                size = size + lit - 257
              elseif lit < 285 then
                nbits = bit.rshift(lit-261,2)
                size = size + bit.lshift(bit.band(lit-261,3)+4,nbits)
              else
                size = 258
              end
              if nbits > 0 then
                size = size + bs:getb(nbits)
              end
              local v = bs:getv(disttable,ndist)
              if v < 4 then
                dist = dist + v
              else
                nbits = bit.rshift(v-2,1)
                dist = dist + bit.lshift(bit.band(v,1)+2,nbits)
                dist = dist + bs:getb(nbits)
              end
              local p = #out-dist+1
              while size > 0 do
                table.insert(out,out[p])
                p = p + 1
                size = size - 1
              end
            end
          until lit == 256
        end

        local function block_dynamic(out,bs)
          local order = { 17, 18, 19, 1, 9, 8, 10, 7, 11, 6, 12, 5, 13, 4, 14, 3, 15, 2, 16 }
          local hlit = 257 + bs:getb(5)
          local hdist = 1 + bs:getb(5)
          local hclen = 4 + bs:getb(4)
          local depths = {}
          for i=1,hclen do
            local v = bs:getb(3)
            depths[order[i]] = v
          end
          for i=hclen+1,19 do
            depths[order[i]] = 0
          end
          local lengthtable,nlen = hufftable_create(depths)
          local i=1
          while i<=hlit+hdist do
            local v = bs:getv(lengthtable,nlen)
            if v < 16 then
              depths[i] = v
              i = i + 1
            elseif v < 19 then
              local nbt = {2,3,7}
              local nb = nbt[v-15]
              local c = 0
              local n = 3 + bs:getb(nb)
              if v == 16 then
                c = depths[i-1]
              elseif v == 18 then
                n = n + 8
              end
              for j=1,n do
                depths[i] = c
                i = i + 1
              end
            else
              error("wrong entry in depth table for literal/length alphabet: "..v);
            end
          end
          local litdepths = {} for i=1,hlit do table.insert(litdepths,depths[i]) end
          local littable,nlit = hufftable_create(litdepths)
          local distdepths = {} for i=hlit+1,#depths do table.insert(distdepths,depths[i]) end
          local disttable,ndist = hufftable_create(distdepths)
          block_loop(out,bs,nlit,ndist,littable,disttable)
        end

        local function block_static(out,bs)
          local cnt = { 144, 112, 24, 8 }
          local dpt = { 8, 9, 7, 8 }
          local depths = {}
          for i=1,4 do
            local d = dpt[i]
            for j=1,cnt[i] do
              table.insert(depths,d)
            end
          end
          local littable,nlit = hufftable_create(depths)
          depths = {}
          for i=1,32 do
            depths[i] = 5
          end
          local disttable,ndist = hufftable_create(depths)
          block_loop(out,bs,nlit,ndist,littable,disttable)
        end

        local function block_uncompressed(out,bs)
          bs:flushb(bit.band(bs.n,7))
          local len = bs:getb(16)
          if bs.n > 0 then
            error("Unexpected.. should be zero remaining bits in buffer.")
          end
          local nlen = bs:getb(16)
          if bit.bxor(len,nlen) ~= 65535 then
            error("LEN and NLEN don't match")
          end
          for i=1,len do
            table.insert(out,bs:next_byte())
          end
        end

        function inflate.main(bs)
          local last,type
          local output = {}
          repeat
            local block
            last = bs:getb(1)
            type = bs:getb(2)
            if type == 0 then
              block_uncompressed(output,bs)
            elseif type == 1 then
              block_static(output,bs)
            elseif type == 2 then
              block_dynamic(output,bs)
            else
              error("unsupported block type")
            end
          until last == 1
          bs:flushb(bit.band(bs.n,7))
          return output
        end

        local crc32_table
        function inflate.crc32(s,crc)
          if not crc32_table then
            crc32_table = {}
            for i=0,255 do
              local r=i
              for j=1,8 do
                r = bit.bxor(bit.rshift(r,1),bit.band(0xedb88320,bit.bnot(bit.band(r,1)-1)))
              end
              crc32_table[i] = r
            end
          end
          crc = bit.bnot(crc or 0)
          for i=1,#s do
            local c = s:byte(i)
            crc = bit.bxor(crc32_table[bit.bxor(c,bit.band(crc,0xff))],bit.rshift(crc,8))
          end
          crc = bit.bnot(crc)
          if crc<0 then
            -- in Lua < 5.2, sign extension was performed
            crc = crc + 4294967296
          end
          return crc
        end

        return inflate
    end)()

    local zzlib = {}

    local function arraytostr(array)
      local tmp = {}
      local size = #array
      local pos = 1
      local imax = 1
      while size > 0 do
        local bsize = size>=2048 and 2048 or size
        local s = string.char(unpack(array,pos,pos+bsize-1))
        pos = pos + bsize
        size = size - bsize
        local i = 1
        while tmp[i] do
          s = tmp[i]..s
          tmp[i] = nil
          i = i + 1
        end
        if i > imax then
          imax = i
        end
        tmp[i] = s
      end
      local str = ""
      for i=1,imax do
        if tmp[i] then
          str = tmp[i]..str
        end
      end
      return str
    end

    local function inflate_gzip(bs)
      local id1,id2,cm,flg = bs.buf:byte(1,4)
      if id1 ~= 31 or id2 ~= 139 then
        error("invalid gzip header")
      end
      if cm ~= 8 then
        error("only deflate format is supported")
      end
      bs.pos=11
      if infl.band(flg,4) ~= 0 then
        local xl1,xl2 = bs.buf.byte(bs.pos,bs.pos+1)
        local xlen = xl2*256+xl1
        bs.pos = bs.pos+xlen+2
      end
      if infl.band(flg,8) ~= 0 then
        local pos = bs.buf:find("\0",bs.pos)
        bs.pos = pos+1
      end
      if infl.band(flg,16) ~= 0 then
        local pos = bs.buf:find("\0",bs.pos)
        bs.pos = pos+1
      end
      if infl.band(flg,2) ~= 0 then
        -- TODO: check header CRC16
        bs.pos = bs.pos+2
      end
      local result = arraytostr(infl.main(bs))
      local crc = bs:getb(8)+256*(bs:getb(8)+256*(bs:getb(8)+256*bs:getb(8)))
      bs:close()
      if crc ~= infl.crc32(result) then
        error("checksum verification failed")
      end
      return result
    end

    -- compute Adler-32 checksum
    local function adler32(s)
      local s1 = 1
      local s2 = 0
      for i=1,#s do
        local c = s:byte(i)
        s1 = (s1+c)%65521
        s2 = (s2+s1)%65521
      end
      return s2*65536+s1
    end

    local function inflate_zlib(bs)
      local result = arraytostr(infl.main(bs))
      bs:close()
      return result
    end

    local function inflate_raw(buf,offset,crc)
      local bs = infl.bitstream_init(buf)
      bs.pos = offset
      local result = arraytostr(infl.main(bs))
      if crc and crc ~= infl.crc32(result) then
        error("checksum verification failed")
      end
      return result
    end

    function zzlib.gunzipf(filename)
      local file,err = io.open(filename,"rb")
      if not file then
        return nil,err
      end
      return inflate_gzip(infl.bitstream_init(file))
    end

    function zzlib.gunzip(str)
      return inflate_gzip(infl.bitstream_init(str))
    end

    function zzlib.inflate(str)
      return inflate_zlib(infl.bitstream_init(str))
    end

    local function int2le(str,pos)
      local a,b = str:byte(pos,pos+1)
      return b*256+a
    end

    local function int4le(str,pos)
      local a,b,c,d = str:byte(pos,pos+3)
      return ((d*256+c)*256+b)*256+a
    end

    local function nextfile(buf,p)
      if int4le(buf,p) ~= 0x02014b50 then
        -- end of central directory list
        return
      end
      -- local flag = int2le(buf,p+8)
      local packed = int2le(buf,p+10)~=0
      local crc = int4le(buf,p+16)
      local namelen = int2le(buf,p+28)
      local name = buf:sub(p+46,p+45+namelen)
      local offset = int4le(buf,p+42)+1
      p = p+46+namelen+int2le(buf,p+30)+int2le(buf,p+32)
      if int4le(buf,offset) ~= 0x04034b50 then
        error("invalid local header signature")
      end
      local size = int4le(buf,offset+18)
      local extlen = int2le(buf,offset+28)
      offset = offset+30+namelen+extlen
      return p,name,offset,size,packed,crc
    end

    function zzlib.files(buf)
      local p = #buf-21
      if int4le(buf,p) ~= 0x06054b50 then
        -- not sure there is a reliable way to locate the end of central directory record
        -- if it has a variable sized comment field
        error(".ZIP file comments not supported")
      end
      local cdoffset = int4le(buf,p+16)+1
      return nextfile,buf,cdoffset
    end

    function zzlib.unzip(buf,arg1,arg2)
      if type(arg1) == "number" then
        -- mode 1: unpack data from specified position in zip file
        return inflate_raw(buf,arg1,arg2)
      end
      -- mode 2: search and unpack file from zip file
      local filename = arg1
      for _,name,offset,size,packed,crc in zzlib.files(buf) do
        if name == filename then
          local result
          if not packed then
            -- no compression
            result = buf:sub(offset,offset+size-1)
          else
            -- DEFLATE compression
            result = inflate_raw(buf,offset,crc)
          end
          return result
        end
      end
      error("file '"..filename.."' not found in ZIP archive")
    end

    return zzlib
end)()
