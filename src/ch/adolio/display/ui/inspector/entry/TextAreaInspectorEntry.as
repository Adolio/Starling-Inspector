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
	import feathers.controls.Label;
	import feathers.controls.TextArea;
	import starling.events.Event;

	/** Entry editing a <code>String</code> in a text area. */
	public class TextAreaInspectorEntry extends InspectorEntry
	{
		private var _label:Label;
		private var _input:TextArea;
		private var _getterFunc:Function;
		private var _setterFunc:Function;

		private var _disableCallback:Boolean = false;

		/**
		 * Creates a text area entry.
		 *
		 * @param title The title of the entry
		 * @param textAreaHeight The height of the text area
		 * @param getterFunc Returns the text: <code>function():String</code>
		 * @param setterFunc Applies the text at each change made by the user: <code>function(value:String):void</code>,
		 *        <code>null</code> for a read-only entry
		 */
		public function TextAreaInspectorEntry(title:String, textAreaHeight:Number, getterFunc:Function, setterFunc:Function = null)
		{
			_title = title;
			_getterFunc = getterFunc;
			_setterFunc = setterFunc;

			_preferredHeight = textAreaHeight;

			_label = new Label();
			_label.styleName = InspectorConfiguration.STYLE_NAME_LABEL_ENTRY_TITLE;
			_label.text = title;
			_label.toolTip = title;

			if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				_label.height = _preferredHeight;

			_label.validate();
			addChild(_label);

			_input = new TextArea();
			_input.styleName = InspectorConfiguration.STYLE_NAME_TEXT_AREA;

			if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				_input.height = _preferredHeight;

			_input.text = getterFunc();
			_input.isEditable = _setterFunc != null;
			_input.validate();
			addChild(_input);

			width = _preferredWidth;
		}

		/** Returns the text shown by the entry. */
		public function getText():String
		{
			return _input.text;
		}

		/** Shows a text, without calling the setter function. */
		public function setText(text:String):void
		{
			_disableCallback = true;
			_input.text = text;
			_disableCallback = false;
		}

		override public function refresh():void
		{
			setText(_getterFunc());
		}

		/** Whether the user can change the text, never for a read-only entry. */
		public function get isEnabled():Boolean
		{
			return _input.isEnabled;
		}

		public function set isEnabled(value:Boolean):void
		{
			_input.isEnabled = value && _setterFunc != null;
		}

		//---------------------------------------------------------------------
		//-- Event handlers
		//---------------------------------------------------------------------

		override protected function onAddedToStage(e:Event):void
		{
			super.onAddedToStage(e);

			_input.addEventListener(Event.CHANGE, onTextValueChanged);
		}

		override protected function onRemovedFromStage(e:Event):void
		{
			super.onRemovedFromStage(e);

			_input.removeEventListener(Event.CHANGE, onTextValueChanged);
		}

		private function onTextValueChanged(e:Event):void
		{
			if (_setterFunc && !_disableCallback)
				_setterFunc(_input.text);
		}

		//---------------------------------------------------------------------
		//-- Accessors
		//---------------------------------------------------------------------

		/** The label showing the title. */
		public function get titleLabel():Label
		{
			return _label;
		}

		/** The text area of the entry. */
		public function get textArea():TextArea
		{
			return _input;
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

			_label.x = _paddingLeft;
			_label.width = getLabelWidth();
			_input.x = _label.x + _label.width + InspectorConfiguration.COMPONENTS_PADDING;
			_input.width = getAvailableWidthForInputComponents();
		}
	}
}