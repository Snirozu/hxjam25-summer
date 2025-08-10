import flixel.addons.display.FlxBackdrop;

class Water extends FlxBackdrop {
    public function new() {
        super(AssetPaths.water__png, X);
        y = FlxG.worldBounds.y + FlxG.worldBounds.height;
    }

    public var activeDelta:Bool = true;
    public var delta:Float = 0;
    public var flip:Bool = false;
    //i love haxeflixel!!!!!!!!!!!
    public var flipOrigin:Float = 0;
    override function update(elapsed) {
        super.update(elapsed);

		if (activeDelta)
		    delta += elapsed;

		if (!flip)
            y = FlxG.worldBounds.y + FlxG.worldBounds.height + -delta * 30 + Math.sin(delta) * 20 + 20;

        //thanks haxeflixel!!!! FOR ALWAYS NOT WORKING PROPERLY FUCK YOU
        else
			y = flipOrigin - height + delta * 20 /*- Math.sin(delta) * 10 - 20*/;
    }
}