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
	import feathers.controls.ToggleSwitch;
	import starling.events.Event;

	/** Toggle switch entry, for a <code>Boolean</code> value. */
	public class ToggleSwitchInspectorEntry extends InspectorEntry
	{
		private var _label:Label;
		private var _toggleSwitch:ToggleSwitch;
		private var _getterFunc:Function;
		private var _setterFunc:Function;

		private var _disableCallback:Boolean = false;

		/**
		 * Creates a toggle switch entry.
		 *
		 * @param title The title of the entry
		 * @param onText The text of the selected state
		 * @param offText The text of the deselected state
		 * @param getterFunc Returns the value: <code>function():Boolean</code>
		 * @param setterFunc Applies a value changed by the user: <code>function(value:Boolean):void</code>,
		 *        <code>null</code> for a read-only entry
		 */
		public function ToggleSwitchInspectorEntry(title:String, onText:String, offText:String, getterFunc:Function, setterFunc:Function = null)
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

			_toggleSwitch = new ToggleSwitch();
			_toggleSwitch.styleName = InspectorConfiguration.STYLE_NAME_TOGGLE_SWITCH;
			_toggleSwitch.isEnabled = setterFunc != null;
			_toggleSwitch.isSelected = _getterFunc();

			if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				_toggleSwitch.height = _preferredHeight;

			_toggleSwitch.onText = onText;
			_toggleSwitch.offText = offText;
			_toggleSwitch.validate();
			addChild(_toggleSwitch);

			width = _preferredWidth;
		}

		/** Returns whether the toggle switch is selected. */
		public function getIsSelected():Boolean
		{
			return _toggleSwitch.isSelected;
		}

		/**
		 * Selects or deselects the toggle switch.
		 *
		 * @param value Whether the toggle switch is selected
		 * @param disableCallback Whether to leave the setter function uncalled
		 */
		public function setIsSelected(value:Boolean, disableCallback:Boolean = true):void
		{
			_disableCallback = disableCallback;
			_toggleSwitch.isSelected = value;
			_disableCallback = false;
		}

		override protected function onAddedToStage(e:Event):void
		{
			super.onAddedToStage(e);

			_toggleSwitch.addEventListener(Event.CHANGE, onCheckValueChanged);

			refresh();
		}

		override protected function onRemovedFromStage(e:Event):void
		{
			super.onRemovedFromStage(e);

			_toggleSwitch.removeEventListener(Event.CHANGE, onCheckValueChanged);
		}

		private function onCheckValueChanged(e:Event):void
		{
			if (_setterFunc && !_disableCallback)
				_setterFunc(_toggleSwitch.isSelected);
		}

		override public function refresh():void
		{
			setIsSelected(_getterFunc(), true);
		}

		/** Whether the user can change the value, never for a read-only entry. */
		public function get isEnabled():Boolean
		{
			return _toggleSwitch.isEnabled;
		}

		public function set isEnabled(value:Boolean):void
		{
			_toggleSwitch.isEnabled = value && _setterFunc != null;
		}

		//---------------------------------------------------------------------
		//-- Accessors
		//---------------------------------------------------------------------

		/** The label showing the title. */
		public function get titleLabel():Label
		{
			return _label;
		}

		/** The toggle switch of the entry. */
		public function get toggleSwitch():ToggleSwitch
		{
			return _toggleSwitch;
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
			_toggleSwitch.x = _label.x + _label.width + InspectorConfiguration.COMPONENTS_PADDING;
			_toggleSwitch.width = getAvailableWidthForInputComponents();
		}
	}
}