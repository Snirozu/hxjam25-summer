import flixel.util.FlxTimer;
import flixel.util.FlxAxes;
import Dialogue.DialogueText;
import flixel.addons.display.FlxBackdrop;
import flixel.util.FlxDirectionFlags;
import flixel.tile.FlxTilemap;
import flixel.addons.editors.ogmo.FlxOgmo3Loader;
import haxe.Timer;

class PlayState extends FlxState {
	public var player:Player;

	public static var redButtonPressed:Bool = false;

	public static var level:Int = 1;
	public static var category:String = 'level';

	public function new(?level:Null<Int>, ?category:String) {
		super();

		if (level != null)
			PlayState.level = Std.int(Math.max(1, level));
		if (category != null)
			PlayState.category = category;
	}

	var levelString:String;

	var map:FlxOgmo3Loader;
	var tiles:FlxTilemap;
	var bg:FlxTilemap;
	var backdrop:FlxBackdrop;
	var dialogue:Dialogue;

	static var firstLaunch:Bool = true;
	static var enteredSRoom:Bool = false;

	override public function create() {
		super.create();

		persistentUpdate = false;
		FlxG.keys.reset();
		FlxG.keys.enabled = true;

		if (firstLaunch) {
			firstLaunch = false;
			var flowers:FlxSprite = new FlxSprite(0, 0, AssetPaths.flowers__png);
			flowers.scale.set(1.5, 1.5);
			var scrim = FlxG.sound.play(AssetPaths.scream__ogg);
			scrim.pause();
			var msg:MessageSubSate = null;
			openSubState(msg = new MessageSubSate([
				'WARNING!',
				'THIS GAME CONTAINS FLOWERS\nDO YOU WANT TO PROCEED?',
				'PRESS Z / SPACE / ENTER\nTO PROCEED',
				'TAKE ROOTS.'
			], null, elapsed -> {
				if (!scrim.playing && msg.curDialogue == 1 && msg.curChar == 'THIS GAME CONTAINS FLOWERS\nDO YOU WA'.length) {
					msg.add(flowers);
					scrim.play();
					FlxG.camera.shake(0.1, 0.25, () -> {
						scrim.stop();
						msg.remove(flowers);
					});
				}
			}));
		}

		levelString = category + level;

		map = new FlxOgmo3Loader(AssetPaths.hxjam25__ogmo, "assets/data/" + levelString + ".json");
		bg = map.loadTilemap(AssetPaths.tilemap__png, "bg");
		tiles = map.loadTilemap(AssetPaths.tilemap__png, "tiles");

		tiles.setTileProperties(3, NONE, (tile, obj) -> {
			//spikes
			doDie();
		});
		tiles.setTileProperties(4, NONE, (tile, obj) -> {
			if (!tile.visible || redButtonPressed) {
				return;
			}
			tile.visible = false;
			redButtonPressed = true;
			dialogue.interactable = true;
			dialogue.defaultColor = FlxColor.WHITE;
			dialogue.setDialogue([{
				text: 'SEARCH FOR THE RED HIDDEN DOOR'
			}]);
		});
		// next level hole
		tiles.setTileProperties(6, NONE);
		tiles.setTileProperties(7, ANY, (tile, obj) -> {
			FlxG.switchState(new PlayState(level + 1));
		});
		tiles.setTileProperties(8, ANY, (tile, obj) -> {
			FlxG.switchState(new PlayState(level - 1));
		});
		tiles.setTileProperties(9, NONE);
		tiles.setTileProperties(10, ANY, (tile, obj) -> {
			if (redButtonPressed) {
				FlxG.switchState(new PlayState(1, 'red'));
			}
		});
		tiles.setTileProperties(11, UP);
		// add(bg);
		add(backdrop = new FlxBackdrop(AssetPaths.bricks__png));
		if (levelString == 'red2') {
			var daBackdrop:FlxBackdrop = new FlxBackdrop(AssetPaths.sky0__png);
			daBackdrop.scrollFactor.set(0.02, 0.02);
			add(daBackdrop);

			var daBackdrop:FlxBackdrop = new FlxBackdrop(AssetPaths.sky1__png);
			daBackdrop.scrollFactor.set(0.1, 0.1);
			add(daBackdrop);

			var daBackdrop:FlxBackdrop = new FlxBackdrop(AssetPaths.sky2__png);
			daBackdrop.scrollFactor.set(0.15, 0.15);
			add(daBackdrop);

			var daBackdrop:FlxBackdrop = new FlxBackdrop(AssetPaths.sky3__png);
			daBackdrop.scrollFactor.set(0.3, 0.3);
			add(daBackdrop);

			backdrop.visible = false;
		}
		add(tiles);

		var levelData = @:privateAccess map.level;

		FlxG.worldBounds.set(0, 0, levelData.width, levelData.height);
		camera.setScrollBoundsRect(FlxG.worldBounds.x, FlxG.worldBounds.y, FlxG.worldBounds.width, FlxG.worldBounds.height);

		player = new Player();
		player.collidesWith.push(tiles);
		map.loadEntities(placeEntities, "entities");
		add(player);

		dialogue = new Dialogue();
		switch (levelString) {
			case 'level1':
				dialogue.setDialogue([{
					text: 'MOVE - ARROWS\nJUMP - Z / SPACE'
				}]);
			case 'level2':
				dialogue.setDialogue([{
					text: 'WALL-JUMP!'
				}]);
			case 'level3':
				dialogue.setDialogue([{
					text: 'LEAN ON WALLS!'
				}]);
			case 'level4':
				// dialogue.dialogueList.push({
				// 	text: 'TAKE YOUR ROOTS!'
				// });
			case 'level5':
				if (!enteredSRoom) {
					enteredSRoom = true;
					dialogue.interactable = true;
					dialogue.defaultColor = 0xf3ba70;
					dialogue.setDialogue([{
						text: 'zzz...',
						startCallback: () -> {
							blud.animation.play('eepy');
						}
					}, {
						text: '...',
						startCallback: () -> {
							blud.animation.play('hands');
						}
					},  {
						text: "I'M GOING TO BE LATE!",
						startCallback: () -> {
							blud.animation.play('shock');
						}
					}, {
						text: "AND THE GAME DOESN'T EVEN HAVE-",
					}, {
						text: "AN UNIQUE GAMEPLAY!!!",
					}, {
						text: "IT'S JUST A PLATFORMER!!!",
					}, {
						text: "WHAT AM I GOING TO DO",
					}, {
						text: '...',
						startCallback: () -> {
							blud.animation.play('shocklook');
						}
					}, {
						text: 'didn\'t see you there',
						startCallback: () -> {
							blud.animation.play('looks');
						}
					}, {
						text: "do you know anything about taking root?"
					}, {
						text: "...",
						startCallback: () -> {
							blud.animation.play('idle');
						}
					}, {
						text: "me neither haha...",
						startCallback: () -> {
							blud.animation.play('grief1');
						}
					}, {
						text: "i'm so tired.",
						startCallback: () -> {
							blud.animation.play('grief2');
						}
					}, {
						text: "hah..."
					}, {
						text: "...",
					}, {
						text: "WAIT I HAVE AN IDEA!",
						startCallback: () -> {
							blud.animation.play('shock');
						}
					}, {
						text: "nevermind, it's stupid",
						startCallback: () -> {
							blud.animation.play('grief2');
						},
						endCallback: () -> {
							FlxTween.tween(blud, {alpha: 0}, 2); 
						}
					}]);
				}
				else {
					blud.visible = false;
				}
			case 'red1':
				var tw = FlxTween.tween(backdrop, {alpha: 0.4}, 3); 
				dialogue.interactable = true;
				dialogue.defaultColor = 0x70c3f3;
				FlxG.camera.flash(FlxColor.BLACK, 4);
				dialogue.setDialogue([
				{
					text: "Well, look who has appeared."
				}, {
					text: "A pathetic sunflower."
				}, {
					text: "You think that you're better than us?",
					startCallback: () -> {
						gnopus.animation.play('idle');	
					}
				}, {
					text: "Drinking of what we breathe?",
				}, {
					text: "You like water so much?",
				},{
					text: "THEN MAY THE FLOOD SWALLOW YOU WHOLE!",
					startCallback: () -> {
						gnopus.animation.play('handsup');	
					}
				}]);
				dialogue.onClose = () -> {
					tw.cancel();
					backdrop.alpha = 1.0;
					backdrop.loadGraphic(AssetPaths.water_background__png);
					FlxG.camera.flash(FlxColor.WHITE, 0.5);
					gnopus.visible = false;

					turnedToAshes = new FlxSprite(AssetPaths.ash__png);
					turnedToAshes.alpha = 0;
					turnedToAshes.x = blud.x + blud.width / 2 - turnedToAshes.width / 2;
					turnedToAshes.y = blud.y + blud.height - turnedToAshes.height;
					add(turnedToAshes);
					add(water = new Water());

					secondWater = new Water();
					secondWater.delta -= 0.5;
					add(secondWater);
				};
			case 'red2':
				FlxG.camera.flash(FlxColor.BLACK, 5);
		}
		add(dialogue);
	}

	var turnedToAshes:FlxSprite;

	var water:Water;
	var secondWater:Water;

	var blud:LivingEntity;
	var gnopus:LivingEntity;
	var floodSwitch:FlxSprite;

	var kot:LivingEntity;

	function placeEntities(entity:EntityData) {
		if (entity.name == "player") {
			player.setPosition(entity.x, entity.y);
		}
		if (entity.name == "who") {
			blud = new LivingEntity(entity.x, entity.y);
			blud.loadGraphic(AssetPaths.blud__png, true, 15, 20);
			blud.animation.add('idle', [0], 2, true);
			blud.animation.add('eepy', [1], 2, true);
			blud.animation.add('shock', [2], 2, true);
			blud.animation.add('shocklook', [3], 2, true);
			blud.animation.add('hands', [4], 2, true);
			blud.animation.add('looks', [5], 2, true);
			blud.animation.add('grief1', [6], 2, true);
			blud.animation.add('grief2', [7], 2, true);
			blud.animation.add('angery', [8], 2, true);
			blud.animation.play('idle');
			blud.collidesWith.push(tiles);
			add(blud);
		}
		if (entity.name == "gnopus") {
			gnopus = new LivingEntity(entity.x, entity.y);
			gnopus.loadGraphic(AssetPaths.gnopus__png, true, 18, 20);
			gnopus.animation.add('idle', [0], 2, true);
			gnopus.animation.add('behind', [1], 2, true);
			gnopus.animation.add('handsup', [2], 2, true);
			gnopus.animation.play('behind');
			gnopus.collidesWith.push(tiles);
			add(gnopus);
		}
		if (entity.name == "floodswitch") {
			floodSwitch = new FlxSprite(entity.x, entity.y);
			floodSwitch.loadGraphic(AssetPaths.water2__png);
			floodSwitch.makeGraphic(entity.width, entity.height, FlxColor.TRANSPARENT);
			floodSwitch.updateHitbox();
			floodSwitch.alpha = 0;
			add(floodSwitch);
		}
	}

	var throwTimeout:Float = 0;
	var throwHold:Float = 0;
	var isThrowing:Bool = false;
	var playerJumpTimer:Float = 0;
	var playerWallJumpTimer:Float = 0;
	var playerJumpHold:Float = 0;
	var playerLastWallDirection:FlxDirectionFlags;
	var inGnopusInteraction:Bool = false;

	override public function update(elapsed:Float) {
		super.update(elapsed);

		backdrop.x += elapsed * 5;
		backdrop.y += elapsed * 5;

		if (levelString == 'red1') {
			if (player.overlaps(blud) && blud.animation.name != 'angery') {
				FlxTween.shake(blud, 0.12, 0.15, FlxAxes.X);
				dialogue.defaultCharDelay = 0.05;
				dialogue.interactable = false;
				dialogue.defaultColor = 0xf3ba70;
				dialogue.setDialogue([{
					text: 'hey! watch out!',
					endCallback: () -> {
						FlxTimer.wait(0.5, () -> {
							dialogue.nextDialogue();
						});
					}
				}, {
					text: 'watch your step next time!',
					charDelay: 0.05
				}]);
				blud.animation.play('angery');
			}
			if (water != null && blud.y + blud.height >= water.y && blud.visible) {
				blud.visible = false;
				turnedToAshes.alpha = 1.0;
				FlxTween.tween(turnedToAshes, {alpha: 0.0}, 3); 
				dialogue.setDialogue([{
					text: 'AAAAAAHH!!!!!',
				}]);
			}
			if (floodSwitch.visible && player.overlaps(floodSwitch)) {
				floodSwitch.visible = false;

				// i love haxeflixel!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
				// not only is flipY working on backdrop sprites
				// also the worldbounds are proper!!!!!!!!
				// not to mention the awesome colision system!!!!!!
				// EVERYTHING IS WORKING PROPERLY!!!!!!!!!

				// water.activeDelta = false;
				// secondWater.activeDelta = false;
				// FlxTween.tween(water, {delta: water.delta - 5}, 2);
				// FlxTween.tween(secondWater, {delta: secondWater.delta - 5}, 2);
				// FlxTimer.wait(2, () -> {
				// 	water.activeDelta = true;
				// 	water.flipOrigin = floodSwitch.y - 20;
				// 	secondWater.activeDelta = true;
				// 	secondWater.flipOrigin = floodSwitch.y - 20;
				// 	water.delta = 0;
				// 	water.flip = true;
				// 	water.loadGraphic(AssetPaths.water2__png);
				// 	secondWater.delta = -0.5;
				// 	secondWater.flip = true;
				// 	secondWater.loadGraphic(AssetPaths.water2__png);
				// });
			}
		}
		if (levelString == 'red2') {
			if (!inGnopusInteraction && player.x >= gnopus.x - 40) {
				inGnopusInteraction = true;
				dialogue.interactable = true;
				dialogue.defaultColor = 0x70c3f3;
				dialogue.setDialogue([
				{
					text: "So close."
				}, {
					text: "..."
				}, {
					text: "They should be just down there."
				}, {
					text: "Finally I can complete my mission!!!",
					endCallback: () -> {
						dialogue.nextDialogue();
						FlxG.keys.enabled = false;

						var dim = new FlxSprite();
						dim.scrollFactor.set(0, 0);
						dim.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
						add(dim);

						var hit = new FlxSprite();
						hit.loadGraphic(AssetPaths.hit__png, true, 50, 20);
						hit.animation.add('hit', [0, 1, 2, 3, 4], 6, false);
						hit.animation.play('hit');

						hit.x = gnopus.x + gnopus.width / 2 - hit.width / 2;
						hit.y = gnopus.y + gnopus.height / 2 - hit.height / 2;
						
						add(hit);

						hit.animation.finishCallback = _ -> {
							remove(hit);
							remove(dim);
							remove(gnopus);

							player.flipX = false;
							player.playAnim('flower', 99999);

							kot = new LivingEntity(gnopus.x, gnopus.y);
							kot.loadGraphic(AssetPaths.kot__png, true, 16, 17);
							kot.animation.add('idle', [0], 2, true);
							kot.animation.add('sitsleep', [1], 2, true);
							kot.animation.add('sit', [2], 2, true);
							kot.animation.add('confused', [3], 2, true);
							kot.animation.add('back', [4], 2, true);
							kot.animation.play('sitsleep');
							kot.collidesWith.push(tiles);
							add(kot);

							FlxG.camera.flash(FlxColor.BLACK, 3);

							FlxTimer.wait(5, () -> {
								kot.animation.play('sit');
							});

							FlxTimer.wait(7, () -> {
								kot.animation.play('idle');
							});

							FlxTimer.wait(9, () -> {
								kot.flipX = true;
							});

							FlxTimer.wait(11, () -> {
								kot.flipX = false;
							});

							FlxTimer.wait(12, () -> {
								kot.animation.play('confused');
							});

							FlxTimer.wait(14, () -> {
								kot.flipX = true;
							});

							FlxTimer.wait(15, () -> {
								dim.alpha = 0;
								add(dim);
								FlxTween.tween(dim, {alpha: 1}, 5);
								FlxTimer.wait(5, () -> {
									FlxG.keys.enabled = true;
									openSubState(new MessageSubSate([
										'YOU\'VE DONE IT.',
										"YOU'VE TAKEN YOUR ROOTS\nINTO THE SOIL",
										"AND SAVED THEIR LIVE TOO",
										"THANK YOU.",
										"- Koruney -",
										"By Snirozu",
										'...',
										'please go play the other entries!',
										'(this game is nowhere good honestly)',
										'BIG shoutouts to logo for making me lose my mind',
										'...',
										'ok bye',
										'...',
										'what are you still doing here?',
										'no there isn\'t new game + or any secrets',
										'hmm.... do you want to hear a fun fact?',
										'this game was meant to be in 3d with a whole different idea',
										'but away3d refused to cooperate with me',
										'and 4 days of jam went to nothing!',
										'awesome right?',
										'...',
										'alright seriously just go play the other entries for the jam!',
									], () -> {
										FlxG.openURL('https://itch.io/jam/haxejam-2025-summer-jam/entries');
										FlxG.keys.enabled = false;
										#if cpp
										Sys.exit(0);
										#end
									}));
								});
							});
						};
					}
				}]);
			}
		}

		if (playerJumpTimer > 0) {
			playerJumpTimer -= elapsed;
		}

		if (playerWallJumpTimer > 0) {
			playerWallJumpTimer -= elapsed;
		}

		if (player.isTouching(FLOOR)) {
			playerJumpTimer = 0.1;
			playerWallJumpTimer = 0;
		}
		else if (player.isTouching(WALL)) {
			player.velocity.y /= 1.15;
			playerWallJumpTimer = 0.3;
			playerJumpTimer = 0;
			if (player.isTouching(LEFT)) {
				playerLastWallDirection = LEFT;
			} 
			else if (player.isTouching(RIGHT)) {
				playerLastWallDirection = RIGHT;
			}
		}

		if (playerJumpHold > 0) {
			playerJumpHold -= elapsed;
		}

		if (player.y + player.height >= FlxG.worldBounds.y + FlxG.worldBounds.height)
			doDie();

		if (water != null && (!water.flip ? player.y >= water.y : player.y <= water.y + water.height))
			doDie();

		dialogue.downPlacing = player.y + player.height / 2 < FlxG.height / 3;
		
		moveCheck(elapsed);
		camera.follow(player, LOCKON);

		if (FlxG.keys.justPressed.ESCAPE || FlxG.keys.justPressed.ENTER) {
			trace(elapsed);
			openSubState(new PauseMenu());
		}
		if (FlxG.keys.justPressed.DELETE) {
			doDie();
		}

		// if (FlxG.keys.justPressed.PAGEUP) {
		// 	FlxG.switchState(new PlayState(level - 1, level - 1 == 0 && category == 'level' ? 'red' : null));
		// }
		// if (FlxG.keys.justPressed.PAGEDOWN) {
		// 	FlxG.switchState(new PlayState(level + 1));
		// }
	}

	function doDie() {
		FlxG.resetState();
		FlxG.signals.postStateSwitch.addOnce(() -> {
			FlxG.camera.flash(FlxColor.BLACK, 0.5);
		});
	}

	function showScore(score:Float, ?object:FlxSprite) {
		if (object == null) {
			object = player;
		}

		var scoreNum = new FlxBitmapText(0, 0, score + '');
		scoreNum.x = object.x + object.width / 2 - scoreNum.width / 2;
		scoreNum.y = object.y + object.height / 2 - scoreNum.height / 2;
		add(scoreNum);

		FlxTween.tween(scoreNum, {y: scoreNum.y - 16}, 0.5);
		FlxTween.tween(scoreNum, {alpha: 0}, 1, {
			onComplete: _ -> {
				scoreNum.destroy();
				remove(scoreNum);
			}
		});
	}

	override function onFocusLost() {
		super.onFocusLost();

		if (subState != null)
			return;

		if (FlxG.keys.enabled)
			openSubState(new PauseMenu());
	}

	function moveCheck(elapsed:Float) {
		var walkSpeed = 4;

		var playAnim = 'idle';

		if (FlxG.keys.pressed.LEFT) {
			player.addGroundVelocityX(-walkSpeed);
			player.flipX = true;
			playAnim = "walk";
		}
		if (FlxG.keys.pressed.RIGHT) {
			player.addGroundVelocityX(walkSpeed);
			player.flipX = false;
			playAnim = "walk";
		}

		var pressedJump = FlxG.keys.pressed.Z || FlxG.keys.pressed.SPACE || FlxG.keys.pressed.UP;
		var justPressedJump = FlxG.keys.justPressed.Z || FlxG.keys.justPressed.SPACE || FlxG.keys.justPressed.UP;

		if (!player.isTouching(UP) && (playerJumpTimer > 0. || playerJumpHold > 0. || playerWallJumpTimer > 0.) && (playerWallJumpTimer > 0. ? justPressedJump : pressedJump)) {
			if (playerJumpHold <= 0 || playerWallJumpTimer > 0) {
				playerJumpHold = 0.35;
				player.velocity.y = -100;
			}

			if (playerWallJumpTimer > 0) {
				if (playerLastWallDirection == LEFT)
					player.velocity.x = 150;
				else
					player.velocity.x = -150;
			}

			player.velocity.y -= 700 * elapsed;
			playAnim = "jump";

			playerJumpTimer = 0;
			playerWallJumpTimer = 0;
		}

		if (!player.isTouching(FLOOR))
			playAnim = 'jump';
		if (player.isTouching(WALL)) {
			playAnim = 'wall';
		}

		player.playAnim(playAnim);
	}
}
