import openfl.ui.Keyboard;
import openfl.events.KeyboardEvent;
import flixel.FlxBasic;

class Dialogue extends FlxTypedGroup<FlxBasic> {
    public var interactable:Bool = false;
	var dialogueList:Array<DialogueText>;
	var text:FlxBitmapText;
	var bg:FlxSprite;
    var dialogueIndex:Int = -1;
    var charIndex:Int = -1;
    public var downPlacing:Bool = false;
	public var defaultColor:FlxColor = FlxColor.WHITE;
	public var onClose:Void->Void;

	public function new(?dialogueList:Array<DialogueText>, ?interactable:Bool = false) {
        super();

		dialogueList ??= [];

		text = new FlxBitmapText(0, 0, '', Util.getPixelFont());
		text.scrollFactor.set(0, 0);
        text.fieldWidth = FlxG.width;
		text.wrap = WORD(LINE_WIDTH);
        text.autoSize = false;

		bg = new FlxSprite();
		bg.scrollFactor.set(0, 0);
		bg.makeGraphic(1, 1, FlxColor.BLACK);
		bg.visible = false;
		add(bg);
		add(text);

		this.interactable = interactable;
		setDialogue(dialogueList);

        FlxG.stage.addEventListener(KeyboardEvent.KEY_DOWN, keyDown);
    }

	public function setDialogue(v:Array<DialogueText>) {
		dialogueList = v;
		dialogueIndex = -1;
		nextDialogue();
	}

    override function destroy() {
        super.destroy();
		FlxG.stage.removeEventListener(KeyboardEvent.KEY_DOWN, keyDown);
    }

    function keyDown(e:KeyboardEvent) {
		if (interactable) {
			if (e.keyCode == Keyboard.ENTER || e.keyCode == Keyboard.Z || e.keyCode == Keyboard.SPACE) {
				if (isTyping() && getDialogue().skippable ?? true) {
					skipDialogue();
                }
				else if (!isTyping()) {
                    nextDialogue();
                }
            }
        }
    }

    public var defaultCharDelay:Float = 0.04;
    var charDelta:Float = 0;

    override function update(elapsed:Float) {
        super.update(elapsed);

		if (charDelta > 0)
		    charDelta -= elapsed;

		if (isTyping() && charDelta <= 0) {
			charDelta = getDialogue().charDelay ?? defaultCharDelay;
			nextChar();
        }

		if (downPlacing) {
			bg.y = FlxG.height - bg.height;
			text.y = bg.y;
        }
        else {
			bg.y = 0;
			text.y = 0;
        }
    }

    public function nextDialogue() {
		if (dialogueIndex + 1 >= dialogueList?.length ?? 0) {
			if (visible && interactable) {
				FlxG.keys.enabled = true;
				visible = false;
				if (onClose != null)
					onClose();
			}
            return;
        }
        visible = true;
		dialogueIndex++;
		charIndex = -1;
		charDelta = 0;
        text.text = '';
		text.color = getDialogue().color ?? defaultColor;
		if (getDialogue().startCallback != null)
			getDialogue().startCallback();
		if (interactable) {
            FlxG.keys.enabled = false;
			FlxG.keys.reset();
		}
    }

	public function skipDialogue() {
		while (isTyping()) {
			nextChar();
        }
	}

    public function nextChar() {
		charIndex++;
		text.text += getDialogue().text.charAt(charIndex);
		bg.scale.set(FlxG.width, text.height);
		bg.updateHitbox();
		bg.visible = true;

		if (!isTyping()) {
			if (getDialogue().endCallback != null)
				getDialogue().endCallback();
        }
    }

    public function isTyping() {
		if (getDialogue() == null)
            return false;
		return charIndex < getDialogue().text.length - 1;
    }

    public function getDialogue() {
		return dialogueList[dialogueIndex];
    }
}

typedef DialogueText = {
    var text:String;
	@:optional var charDelay:Null<Float>;
	/**
	 * default: true
	 */
	@:optional var skippable:Null<Bool>;
	@:optional var startCallback:Void->Void;
	@:optional var endCallback:Void->Void;
	@:optional var color:Null<FlxColor>;
}