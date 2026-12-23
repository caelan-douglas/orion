extends Ship
class_name PlayerShip

var friend_overlay_scene : PackedScene = preload("res://data/scene/ui/player_overlay.tscn")

const AIM_RANGE : float = 0.2
var near_terrain : bool = false
var last_velocity : Vector3 = Vector3.ZERO

var aim_sensitivity : float = 0.02
var crosshair_pos : Vector2 = Vector2.ZERO

var invert_y : bool = false

@onready var _terrain_area : Area3D = $TerrainArea

func _enter_tree() -> void:
	set_multiplayer_authority(int(name))

func _ready() -> void:
	super()
	add_to_group(&"players")
	go_to_spawn()
	
	body_entered.connect(_on_body_entered)
	Data.pref_changed.connect(_on_pref_changed)
	_on_pref_changed()
	
	for w in weapons:
		w.init_synchronizer()
	
	if is_multiplayer_authority():
		$Crosshair.visible = true
		Context.player = self
		Context.camera.target = self
		_check_terrain()
	else:
		# get all player data w. names
		if !multiplayer.is_server():
			Context.update_peer_data.rpc_id(1)
			await Context.player_data_updated
		
		var overlay := friend_overlay_scene.instantiate() as PlayerOverlay
		overlay.friend_id = str(get_multiplayer_authority())
		overlay.friend_display_name = Context.player_data[name]["display_name"]
		overlay.ship = self
		Context.hud.add_child(overlay)

func _on_body_entered(body : PhysicsBody3D) -> void:
	if !multiplayer.is_server(): return
	
	var damage_rel_vel := clampf(remap(absf(last_velocity.length_squared() - linear_velocity.length_squared()), 500, 2300, 0, 1), 0, 1)
	if damage_rel_vel < 0.01: return
	
	shield = shield - damage_rel_vel * 55

func _on_pref_changed() -> void:
	invert_y = Data.prefs["invert_y"] as bool

@rpc("any_peer", "call_local", "reliable")
func go_to_spawn() -> void:
	if multiplayer.get_remote_sender_id() != 1 &&\
	multiplayer.get_remote_sender_id() != 0 &&\
	multiplayer.get_remote_sender_id() != multiplayer.get_unique_id(): return
	
	var spawnpoint : Node3D = get_tree().get_nodes_in_group(&"spawnpoint_player").pick_random()
	global_position = spawnpoint.global_position
	global_rotation = spawnpoint.global_rotation

func _check_terrain() -> void:
	await get_tree().create_timer(0.5).timeout
	near_terrain = _terrain_area.has_overlapping_bodies()
	_check_terrain()

func _on_shield_changed() -> void:
	if shield < 1:
		if multiplayer.is_server():
			await get_tree().create_timer(10).timeout
			go_to_spawn.rpc_id(get_multiplayer_authority())
			shield = shield_max
			Context.wave_handler.team_lives -= 1
		elif is_multiplayer_authority():
			if Context.wave_handler.team_lives > 0:
				var spectate_ships := get_tree().get_nodes_in_group(&"players")
				if spectate_ships.size() > 1:
					spectate_ships.erase(self)
				var spec_ship : Ship = spectate_ships.pick_random()
				Context.camera.target = spec_ship
				var spec_display_name : String = Context.player_data[str(Context.camera.target.get_multiplayer_authority())]["display_name"]
				for i in range(10, 0, -1):
					Notification.show_notification("Spectating %s\nRespawn in %s" % [spec_display_name, i], 1000)
					await get_tree().create_timer(1).timeout
				Context.camera.target = self

func _physics_process(delta: float) -> void:
	# handle input before base ship process
	if is_multiplayer_authority():
		_handle_input()
	
	# base ship process
	super(delta)
	last_velocity = linear_velocity

func _handle_input() -> void:
	if !is_multiplayer_authority(): return
	
	if Input.is_action_pressed("brake"): 
		thrust -= 0.01
	else:
		thrust += 0.01
	
	pitch = Input.get_axis("pitch_up", "pitch_down") if invert_y else Input.get_axis("pitch_down", "pitch_up")
	roll = Input.get_axis("roll_left", "roll_right")

	var weapon_dir : Vector3 = -transform.basis.z
	# Set weapon targets
	for weapon : Weapon in weapons:
		# Weapon aim dir
		if Context.is_using_controller:
			weapon_dir += transform.basis.y * Input.get_axis("aim_down", "aim_up") * AIM_RANGE
			weapon_dir += transform.basis.x * Input.get_axis("aim_left", "aim_right") * AIM_RANGE
		else:
			weapon_dir += transform.basis.y * crosshair_pos.y * AIM_RANGE
			weapon_dir += transform.basis.x * crosshair_pos.x * AIM_RANGE
		# update visual
		if $Crosshair:
			$Crosshair.global_position = global_position + (weapon_dir * 35)
	
	if Input.is_action_pressed("fire_primary"):
		for weapon : Weapon in weapons:
			if weapon.weapon_rank == Weapon.Rank.PRIMARY:
				weapon.fire.rpc_id(1, weapon_dir)
	if Input.is_action_pressed("fire_secondary"):
		for weapon : Weapon in weapons:
			if weapon.weapon_rank == Weapon.Rank.SECONDARY:
				weapon.fire.rpc_id(1, weapon_dir)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var crosshair_delta : Vector2 = event.relative.rotated(rotation.z - Context.camera.rotation.z)
		crosshair_pos.x += crosshair_delta.x * aim_sensitivity
		crosshair_pos.y += -crosshair_delta.y * aim_sensitivity
		crosshair_pos = crosshair_pos.clamp(Vector2(-1, -1), Vector2(1, 1))
