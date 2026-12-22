class_name Bounce
extends RefCounted
## A monster's jump, with real physics: launched up, gravity pulls it back down, and each landing
## gives back only part of its speed (RESTITUTION), so every bounce is lower until it settles and
## stands still. Its body is a damped spring: it stretches tall while flying fast and squashes wide
## on each landing, then wobbles back to its normal shape.
##
## Heights are fractions of the first jump (it peaks at 1.0); the caller multiplies by pixels.
## Stepped in small fixed steps, so a slow tablet sees the same jump as a fast one.

## Time to the top of the first jump.
const RISE_SECONDS: float = 0.22
## Share of the landing speed it bounces back with.
const RESTITUTION: float = 0.42
## Slower than this after a landing (a share of the launch speed), it stops bouncing.
const STOP_SHARE: float = 0.12
## The body spring: stiffness and damping (about 40% of critical: two small wobbles).
const _STIFFNESS: float = 320.0
const _DAMPING: float = 14.0
## How much a landing (at full launch speed) squashes, and how much full speed stretches.
const _LANDING_KICK: float = 2.6
const _STRETCH: float = 0.07
const _MAX_SQUASH: float = 0.18
const _STEP: float = 1.0 / 240.0

const GRAVITY: float = 2.0 / (RISE_SECONDS * RISE_SECONDS)
const LAUNCH_SPEED: float = GRAVITY * RISE_SECONDS

## How high it is now (0 = on the ground).
var height: float = 0.0
## Up is positive.
var velocity: float = 0.0
var _flying: bool = false
## The body spring: >0 is squashed (wide and flat), <0 stretched (tall and thin).
var _squash: float = 0.0
var _squash_speed: float = 0.0
var _left_over: float = 0.0


## Jumps up from the ground (again, if it already was).
func launch() -> void:
	height = maxf(height, 0.0)
	velocity = LAUNCH_SPEED
	_flying = true


func step(delta: float) -> void:
	_left_over += delta
	while _left_over >= _STEP:
		_left_over -= _STEP
		_tick(_STEP)


func _tick(dt: float) -> void:
	if _flying:
		velocity -= GRAVITY * dt
		height += velocity * dt
		if height <= 0.0 and velocity < 0.0:
			var impact: float = -velocity
			height = 0.0
			_squash_speed += _LANDING_KICK * impact / LAUNCH_SPEED * sqrt(_STIFFNESS) * 0.1
			velocity = impact * RESTITUTION
			if velocity < LAUNCH_SPEED * STOP_SHARE:
				velocity = 0.0
				_flying = false
	# The body springs toward its normal shape (semi-implicit Euler: stable at this step).
	_squash_speed += (-_STIFFNESS * _squash - _DAMPING * _squash_speed) * dt
	_squash += _squash_speed * dt
	if not _flying and absf(_squash) < 0.002 and absf(_squash_speed) < 0.02:
		_squash = 0.0
		_squash_speed = 0.0


func is_resting() -> bool:
	return not _flying and _squash == 0.0


## Its shape now, as a scale (x wider when squashed, y taller when stretched; area about kept).
func scale() -> Vector2:
	if is_resting():
		return Vector2.ONE
	var amount: float = _squash
	if _flying:
		amount -= absf(velocity) / LAUNCH_SPEED * _STRETCH
	amount = clampf(amount, -_MAX_SQUASH, _MAX_SQUASH)
	return Vector2(1.0 + amount, 1.0 - amount)
