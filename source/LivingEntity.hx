import flixel.system.FlxAssets.FlxGraphicAsset;
import flixel.FlxBasic;

class LivingEntity extends FlxSprite {
    public var collidesWith:Array<FlxBasic> = [];
    public var hasGravity(default, set):Bool = true;

	public function new(?X:Float = 0, ?Y:Float = 0, ?SimpleGraphic:FlxGraphicAsset) {
        super(X, Y, SimpleGraphic);

		hasGravity = hasGravity;
    }

    override function update(elapsed) {
        super.update(elapsed);

        for (obj in collidesWith) {
            FlxG.collide(this, obj);
        }
    }

    function set_hasGravity(v) {
        if (v) {
			acceleration.y = 700;
        }
        else {
			acceleration.y = 0;
        }
		return hasGravity = v;
    }
}