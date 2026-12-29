class_name VoiceCode
extends RefCounted
## Squeezes speech into small packets: 40 milliseconds at 16 kHz, four bits for every sample (IMA ADPCM).
## Every packet stands on its own, so a lost one only leaves a tiny hole.

const RATE := 16000
const SAMPLES := 640
## Where the wave starts (2 bytes), how big its steps are (1), and the steps.
const HEADER := 3
const PACKET_BYTES := HEADER + SAMPLES / 2

const STEPS: PackedInt32Array = [7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31, 34, 37, 41, 45, 50, 55, 60, 66, 73, 80, 88, 97, 107, 118, 130, 143,
	157, 173, 190, 209, 230, 253, 279, 307, 337, 371, 408, 449, 494, 544, 598, 658, 724, 796, 876, 963, 1060, 1166, 1282, 1411, 1552, 1707, 1878, 2066, 2272,
	2499, 2749, 3024, 3327, 3660, 4026, 4428, 4871, 5358, 5894, 6484, 7132, 7845, 8630, 9493, 10442, 11487, 12635, 13899, 15289, 16818, 18500, 20350, 22385,
	24623, 27086, 29794, 32767]
const CHANGES: PackedInt32Array = [-1, -1, -1, -1, 2, 4, 6, 8]

## How big the steps were at the end of the last packet, to go on from there.
var _index := 0


func pack(samples: PackedFloat32Array) -> PackedByteArray:
	var packet := PackedByteArray()
	packet.resize(PACKET_BYTES)
	var at := clampi(int(samples[0] * 32767.0), -32768, 32767)
	var index := _index
	packet.encode_s16(0, at)
	packet[2] = index
	for i in SAMPLES:
		var step := STEPS[index]
		var way := clampi(int(samples[i] * 32767.0), -32768, 32767) - at
		var code := mini(7, absi(way) * 4 / step)
		var move := (step * (code * 2 + 1)) >> 3
		if way < 0:
			at = maxi(-32768, at - move)
			code |= 8
		else:
			at = mini(32767, at + move)
		index = clampi(index + CHANGES[code & 7], 0, STEPS.size() - 1)
		packet[HEADER + (i >> 1)] |= code << (4 * (i & 1))
	_index = index
	return packet


## Whether this could be a packet at all. Whatever is in it then, it can only sound bad.
static func is_packet(packet: PackedByteArray) -> bool:
	return packet.size() == PACKET_BYTES and packet[2] < STEPS.size()


static func unpack(packet: PackedByteArray) -> PackedFloat32Array:
	var samples := PackedFloat32Array()
	samples.resize(SAMPLES)
	var at := packet.decode_s16(0)
	var index := packet[2]
	for i in SAMPLES:
		var code := (packet[HEADER + (i >> 1)] >> (4 * (i & 1))) & 15
		var move := (STEPS[index] * ((code & 7) * 2 + 1)) >> 3
		at = clampi(at - move if code & 8 else at + move, -32768, 32767)
		index = clampi(index + CHANGES[code & 7], 0, STEPS.size() - 1)
		samples[i] = at / 32768.0
	return samples


## How loud it is, from 0 to 1.
static func loudness(samples: PackedFloat32Array) -> float:
	var sum := 0.0
	for sample in samples:
		sum += sample * sample
	return sqrt(sum / maxi(1, samples.size()))
