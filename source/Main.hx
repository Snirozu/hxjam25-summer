class Main extends Sprite {
	public function new() {
		super();

		addChild(new FlxGame(144, 132, PlayState, 144, 144));
		#if html5
		addChild(new openfl.display.Bitmap(new openfl.display.BitmapData(openfl.Lib.application.window.width, 1, false, FlxColor.BLACK)));
		#end
	}
}
