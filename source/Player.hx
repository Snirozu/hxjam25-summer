class Player extends LivingEntity {
	var _animFPS = 6;

	public function new() {
		super();

		loadGraphic(AssetPaths.player__png, true, 14, 20);
		animation.add("idle", [0], _animFPS, true);
		animation.add("walk", [1, 0], _animFPS, true);
		animation.add("jump", [2], _animFPS, false);
		animation.add("wall", [3], _animFPS, false, true);
		animation.add("flower", [4], _animFPS, false, true);
		playAnim("idle");

		setSize(10, 15);
		offset.set(2, 5);

		maxVelocity.y = 500;
		maxGroundVelocity.x = 70;
		drag.x = 350;
	}

	var maxGroundVelocity:FlxPoint = new FlxPoint();
	public function addGroundVelocityX(vx:Float) {
		if (velocity.x > maxGroundVelocity.x) {
			if (vx > 0)
				return;
		}
		else if (velocity.x < -maxGroundVelocity.x) {
			if (vx < 0)
				return;
		}

		velocity.x += vx;
	}

	var animTime:Float = 0;
	var nextAnim:String = '';

	public function playAnim(name:String, animTime:Float = 0) {
		if (animation?.curAnim?.name == name)
			return;

		if (animTime <= 0 && this.animTime > 0) {
			nextAnim = name;
			return;
		}

		nextAnim = null;
		this.animTime = animTime;
		animation.play(name, true);
	}

	public function skipAnim() {
		playAnim(nextAnim);
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		if (animTime > 0) {
			animTime -= elapsed;

			if (animTime <= 0) {
				skipAnim();
			}
		}

		if (x <= FlxG.worldBounds.x)
			x = FlxG.worldBounds.x;
		if (x + width >= FlxG.worldBounds.x + FlxG.worldBounds.width)
			x = FlxG.worldBounds.y + FlxG.worldBounds.width - width;

		// if (y <= FlxG.worldBounds.y)
		// 	y = FlxG.worldBounds.y;
		if (y + height >= FlxG.worldBounds.y + FlxG.worldBounds.height)
			y = FlxG.worldBounds.y + FlxG.worldBounds.height - height;
	}
}