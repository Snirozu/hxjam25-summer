import flixel.text.FlxText;

class MessageSubSate extends FlxSubState {
	var updateCallback:Float->Void = null;

	var daMsg:Array<String> = [];

	var text:FlxBitmapText;

	public function new(msgs:Array<String>, ?closeCallback:Void->Void, ?updateCallback:Float->Void) {
		super();

		daMsg = msgs;
		this.closeCallback = closeCallback;
		this.updateCallback = updateCallback;

		var bg = new FlxSprite(0, 0);
		bg.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		bg.scrollFactor.set(0, 0);
		add(bg);

		text = new FlxBitmapText(0, 0, '', Util.getPixelFont());
		text.scrollFactor.set(0, 0);
		text.alignment = CENTER;
		text.screenCenter(XY);
		text.fieldWidth = FlxG.width;
		text.wrap = WORD(LINE_WIDTH);
		text.autoSize = false;

		// var bigBlackSquare = new FlxSprite();
		// bigBlackSquare.scrollFactor.set(0, 0);
		// bigBlackSquare.makeGraphic(Std.int(text.width) + 16 * 2, Std.int(text.height) + 16 * 2, FlxColor.BLACK);
		// bigBlackSquare.screenCenter(XY);

		text.text = '';

		// add(bigBlackSquare);
		add(text);
	}

	var delay:Float = 0;
	public var curChar:Int = 0;
	public var curDialogue:Int = 0;

	override function update(elapsed:Float) {
		super.update(elapsed);

		if (delay > 0)
			delay -= elapsed;
		
		if (delay <= 0 && curDialogue < daMsg.length && curChar < daMsg[curDialogue].length) {
			text.text += daMsg[curDialogue].charAt(curChar);
			text.screenCenter(XY);
			curChar++;
			delay = 0.06;
		}
		else {
			if (FlxG.keys.justPressed.Z || FlxG.keys.justPressed.SPACE || FlxG.keys.justPressed.ENTER) {
				if (curChar >= daMsg[curDialogue].length) {
					if (curDialogue + 1 < daMsg.length) {
						text.text = '';
						curDialogue++;
						curChar = 0;
					}
					else {
						close();
					}
				}
			}
		}

		if (updateCallback != null)
			updateCallback(elapsed);
	}
}
