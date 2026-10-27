// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.ui.inspector.entry
{
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import ch.adolio.display.ui.inspector.panel.ColorSelectorPanel;
	import feathers.controls.Label;
	import feathers.controls.TextInput;
	import feathers.events.FeathersEventType;
	import starling.display.Quad;
	import starling.display.Sprite;
	import starling.events.Event;
	import starling.events.Touch;
	import starling.events.TouchEvent;
	import starling.events.TouchPhase;

	/**
	 * Color entry: a preview opening the shared color selector, & a text input of the hexadecimal color.
	 */
	public class ColorInspectorEntry extends InspectorEntry
	{
		private var _label:Label;
		private var _previewColor:Quad;
		private var _colorTextInput:TextInput;

		private var _getterFunc:Function;
		private var _setterFunc:Function;

		private static var _colorPickerPanel:ColorSelectorPanel;
		private var _previewContainer:Sprite;

		/** Disposes the color selector shared by the color entries, when created: the next opening creates a new one. */
		public static function disposeColorSelector():void
		{
			if (_colorPickerPanel)
			{
				_colorPickerPanel.removeFromParent(true);
				_colorPickerPanel = null;
			}
		}

		/**
		 * Creates a color entry.
		 *
		 * @param title The title of the entry
		 * @param getterFunc Returns the RGB color, without alpha: <code>function():uint</code>
		 * @param setterFunc Applies a color changed by the user: <code>function(value:uint):void</code>, <code>null</code>
		 *        for a read-only entry, which neither opens the color selector nor accepts typed colors
		 */
		public function ColorInspectorEntry(title:String, getterFunc:Function, setterFunc:Function = null)
		{
			_title = title;
			_getterFunc = getterFunc;
			_setterFunc = setterFunc;

			_label = new Label();
			_label.styleName = InspectorConfiguration.STYLE_NAME_LABEL_ENTRY_TITLE;
			_label.text = title;
			_label.toolTip = title;

			if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				_label.height = _preferredHeight;

			_label.validate();
			addChild(_label);

			var color:uint = 0;
			color = _getterFunc();

			// color text input
			_colorTextInput = new TextInput();
			_colorTextInput.styleName = InspectorConfiguration.STYLE_NAME_TEXT_INPUT;

			if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				_colorTextInput.height = _preferredHeight;

			_colorTextInput.text = ColorSelectorPanel.colorToHexString(color);
			_colorTextInput.restrict = "0-9a-fA-FxX#";
			_colorTextInput.isEditable = setterFunc != null;
			_colorTextInput.validate();
			addChild(_colorTextInput);

			// color preview, kept visible when the text input has little or no height
			var bgMargin:Number = 2;
			var previewSize:Number = Math.max(_colorTextInput.height, 2 * bgMargin + 1);
			_previewContainer = new Sprite();
			var previewBackground:Quad = new Quad(previewSize, previewSize, 0x0);
			_previewContainer.addChild(previewBackground);
			_previewColor = new Quad(previewSize - 2*bgMargin, previewSize - 2*bgMargin, color);
			_previewColor.x = bgMargin;
			_previewColor.y = bgMargin;
			_previewColor.useHandCursor = true;
			_previewContainer.addChild(_previewColor);
			addChild(_previewContainer);

			width = _preferredWidth;
		}

		/** Returns the RGB color shown by the entry. */
		public function getColor():uint
		{
			return _previewColor.color;
		}

		/** Shows an RGB color, & applies it unless the callback is disabled. */
		public function setColor(color:uint, disableCallback:Boolean = true):void
		{
			_previewColor.color = color;
			_colorTextInput.text = ColorSelectorPanel.colorToHexString(color);

			if (_setterFunc && !disableCallback)
				_setterFunc(color);
		}

		/** Applies the typed color, or shows the current color again when the text is not a color or is unchanged. */
		private function applyTypedColor():void
		{
			var color:Number = ColorSelectorPanel.hexStringToColor(_colorTextInput.text);
			if (isNaN(color) || color == _previewColor.color)
				setColor(_previewColor.color);
			else
				setColor(color, false);
		}

		//---------------------------------------------------------------------
		//-- Event handlers
		//---------------------------------------------------------------------

		override protected function onAddedToStage(e:Event):void
		{
			super.onAddedToStage(e);

			addEventListener(TouchEvent.TOUCH, onTouched);
			_colorTextInput.addEventListener(FeathersEventType.ENTER, onColorTextInputCommitted);
			_colorTextInput.addEventListener(FeathersEventType.FOCUS_OUT, onColorTextInputCommitted);

			refresh();
		}

		override protected function onRemovedFromStage(e:Event):void
		{
			super.onRemovedFromStage(e);

			removeEventListener(TouchEvent.TOUCH, onTouched);
			_colorTextInput.removeEventListener(FeathersEventType.ENTER, onColorTextInputCommitted);
			_colorTextInput.removeEventListener(FeathersEventType.FOCUS_OUT, onColorTextInputCommitted);

			if (_colorPickerPanel)
				_colorPickerPanel.colorChanged.remove(onPickerColorChanged);
		}

		private function onColorTextInputCommitted(e:Event):void
		{
			applyTypedColor();
		}

		private function onTouched(e:TouchEvent):void
		{
			// the color selector is only offered to edit the color
			var touch:Touch = e.getTouch(_previewContainer);
			if (touch && touch.phase == TouchPhase.ENDED && _setterFunc != null)
			{
				if (!_colorPickerPanel)
					_colorPickerPanel = new ColorSelectorPanel();

				// if possible, place the color selector aside the current inspector
				if (_inspector)
				{
					_colorPickerPanel.x = _inspector.x + _inspector.width + InspectorConfiguration.COMPONENTS_PADDING;
					_colorPickerPanel.y = touch.getLocation(InspectorConfiguration.ROOT_LAYER).y;
				}

				// force stage re-addition to perform checks
				if (_colorPickerPanel.parent != null)
					_colorPickerPanel.removeFromParent();

				// setup & add to stage
				InspectorConfiguration.ROOT_LAYER.addChild(_colorPickerPanel);
				_colorPickerPanel.title = _label.text;
				_colorPickerPanel.entry = this;
				_colorPickerPanel.colorChanged.removeAll();
				_colorPickerPanel.color = _previewColor.color;
				_colorPickerPanel.colorChanged.add(onPickerColorChanged);
			}
		}

		private function onPickerColorChanged(color:uint):void
		{
			setColor(color, false);
		}

		override public function refresh():void
		{
			setColor(_getterFunc(), true);
		}

		//---------------------------------------------------------------------
		//-- Size management
		//---------------------------------------------------------------------

		override public function get width():Number
		{
			return _preferredWidth;
		}

		override public function set width(value:Number):void
		{
			_preferredWidth = value;

			_label.width = getLabelWidth();
			_colorTextInput.width = getAvailableWidthForInputComponents() - (_previewContainer.width + InspectorConfiguration.COMPONENTS_PADDING);

			_label.x = _paddingLeft;
			_previewContainer.x = _label.x + _label.width + InspectorConfiguration.COMPONENTS_PADDING;
			_colorTextInput.x = _previewContainer.x + _previewContainer.width + InspectorConfiguration.COMPONENTS_PADDING;
		}
	}
}