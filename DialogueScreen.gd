extends Node

@onready var dialoguesound = $Dialogue
@onready var enemydialoguesound = $enemydialogue
# Store textures for Sonic and Tails
var sonic_textures = {
	"amused": preload("res://Tails/sonicamu.png"),
	"confused": preload("res://Tails/soniccon.png"),
	"determined": preload("res://Tails/sonicdet.png"),
	"wait": preload("res://Tails/sonicdis.png"),
	"annoyed": preload("res://Tails/sonicimp.png"),
	"talking": preload("res://Tails/sonicinq.png"),
	"mad": preload("res://Tails/sonicmad.png"),
	"tired": preload("res://Tails/sonicsle.png"),
	"smug": preload("res://Tails/sonicsmg.png")
}

var tails_textures = {
	"confused": preload("res://Tails/tailscon.png"),
	"determined": preload("res://Tails/tailsdet.png"),
	"excited": preload("res://Tails/tailsexc.png"),
	"smile": preload("res://Tails/tailsgen.png"),
	"thinking": preload("res://Tails/tailsinq.png"),
	"scared": preload("res://Tails/tailssca.png"),
	"ugh": preload("res://Tails/tailsugh.png")
}

# Node references for Sonic and Tails portraits
var sonic_portrait
var tails_portrait

# References for enemy TextureRects (You will need to set these up in your scene)
var enemy1
var enemy2
var enemy3

# Dialogue data
var dialogue = [
	{"speaker": "Tails", "text": "Hey Sonic! What's up?", "emotion": "smile"},
	{"speaker": "Sonic", "text": "Hey Tails! Where are you? You’re still dropping by to help out, right?", "emotion": "talking"},
	{"speaker": "Tails", "text": "Of course! Me and the Tornado just touched down in Green Hill.", "emotion": "smile"},
	{"speaker": "Sonic", "text": "Awesome! Me, Amy, and Knuckles are already here. We’ve been waiting for you!", "emotion": "talking"},
	{"speaker": "Sonic", "text": "But hey, today’s the big day, huh? Your first solo adventure. How’re you feeling?", "emotion": "talking"},
	{"speaker": "Tails", "text": "A little nervous, honestly... but also excited! I think it’s time I journey on my own.", "emotion": "excited"},
	{"speaker": "Sonic", "text": "You’ve got this, buddy. But, not gonna lie, I’m gonna miss having you around.", "emotion": "talking"},
	{"speaker": "Tails", "text": "I’ll only be gone for a bit, Sonic. It’s not like I’m moving away or anything.", "emotion": "smile"},
	{"speaker": "Sonic", "text": "I know, I know... just feels weird, you know?", "emotion": "talking"},
	{"speaker": "Tails", "text": "I’ll miss you too. But don’t worry! We’ll team up again before you know it.", "emotion": "smile"},
	{"speaker": "Tails", "text": "Oh no... Sonic! We got trouble!", "emotion": "scared"},
	{"speaker": "Tails", "text": "Some of Eggmans forces just landed in Greenhill!", "emotion": "scared"},
	{"speaker": "Sonic", "text": "Yea! They're near us too. Me, Amy, and Knuckles will handle the ones here. Can you handle the ones in your area?", "emotion": "determined"},
	{"speaker": "Tails", "text": "Yea. In fact, I been meaning to try out a remodeled version of one of my old gadgets anyway.", "emotion": "determined"},
	{"speaker": "Sonic", "text": "Ok! Be safe out there!", "emotion": "determined"},
	{"speaker": "Tails", "text": "I will. Same for you guys too!", "emotion": "determined"}
]

var current_index = 0

# Typing effect speed
var typing_speed = 0.01  # Adjust to your preference
var typing_timer = Timer.new()
var current_text = ""

# Initial setup, including setting references for the portraits and enemies
func _ready():
	# Get references to TextureRect nodes (Sonic and Tails portraits)
	dialoguesound.play()
	sonic_portrait = $Sonic
	tails_portrait = $Tails

	# Get references to enemy TextureRect nodes (You must set these up in the scene)
	enemy1 = $Enemy1  # Reference to enemy 1 texture rect
	enemy2 = $Enemy2  # Reference to enemy 2 texture rect
	enemy3 = $Enemy3  # Reference to enemy 3 texture rect

	# Get references for speech bubble
	var speech_bubble = $speechbubble # Assuming you have a speech bubble node
	var dialogue_label =$speechbubble/Label  # Label to display text

	# Add and configure Timer for typing effect
	add_child(typing_timer)
	typing_timer.wait_time = typing_speed
	typing_timer.one_shot = true
	typing_timer.connect("timeout", Callable(self, "_on_typing_timeout"))

	# Initially hide the enemies
	enemy1.visible = false
	enemy2.visible = false
	enemy3.visible = false

	# Start the dialogue
	display_dialogue()

# Function to update dialogue and manage portrait and enemy visibility
func display_dialogue():
	var entry = dialogue[current_index]
	$Tails/Label.text = entry['text']  # Update the dialogue text
	$Sonic/Label.text = entry['text']  # Update Sonic's dialogue text (for now, only one label is used)

	# Start the typing effect
	current_text = entry['text']
	$speechbubble/Label.text = " "  # Clear the label before starting the typing
	typing_timer.start()

	# Change portrait based on the speaker and emotion
	if entry["speaker"] == "Sonic":
		sonic_portrait.texture = sonic_textures[entry["emotion"]]
		tails_portrait.visible = false
		sonic_portrait.visible = true
	elif entry["speaker"] == "Tails":
		tails_portrait.texture = tails_textures[entry["emotion"]]
		sonic_portrait.visible = false
		tails_portrait.visible = true

	# Check if we need to show enemies at specific dialogue points
	handle_enemy_appearance()

# Function to control when enemies appear
func handle_enemy_appearance():
	# Define when each enemy should appear based on the dialogue index
	if current_index == 11:  # When Tails says "Oh no... Sonic! Trouble up ahead!"
		dialoguesound.stop()
		enemydialoguesound.play()
		show_enemy(enemy1)  # Enemy 1 appears
		show_enemy(enemy2)  # Enemy 2 appears
		show_enemy(enemy3)  # Enemy 3 appears

# Function to show an enemy TextureRect
func show_enemy(enemy):
	enemy.visible = true

# Typing effect timeout callback
func _on_typing_timeout():
	var entry = dialogue[current_index]
	var label = $speechbubble/Label
	label.text = current_text  # Show the full text after typing is complete

# Handle player input to continue dialogue
func _input(event):
	if event.is_action_pressed("ui_accept"):  # Click or Enter to continue
		current_index += 1
		if current_index < dialogue.size():
			display_dialogue()  # Continue to next dialogue
		else:
			# Once all dialogue is done, transition to gameplay
			start_gameplay()

# Transition to the main gameplay scene
func start_gameplay():
	get_tree().change_scene_to_file("res://Scenes/Main.tscn")

