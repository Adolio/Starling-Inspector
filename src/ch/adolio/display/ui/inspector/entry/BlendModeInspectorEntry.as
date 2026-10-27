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
	import starling.display.BlendMode;

	/** Entry choosing a Starling blend mode. */
	public class BlendModeInspectorEntry extends PickerListInspectorEntry
	{
		private static const BLEND_MODE_ITEMS:Array = [
			{ label:"Add", value:BlendMode.ADD },
			{ label:"Auto", value:BlendMode.AUTO },
			{ label:"Below", value:BlendMode.BELOW },
			{ label:"Erase", value:BlendMode.ERASE },
			{ label:"Mask", value:BlendMode.MASK },
			{ label:"Multiply", value:BlendMode.MULTIPLY },
			{ label:"None", value:BlendMode.NONE },
			{ label:"Normal", value:BlendMode.NORMAL },
			{ label:"Screen", value:BlendMode.SCREEN }
		];

		/**
		 * Creates a blend mode entry.
		 *
		 * @param title The title of the entry
		 * @param getterFunc Returns the blend mode: <code>function():String</code>
		 * @param setterFunc Applies a blend mode chosen by the user: <code>function(value:String):void</code>,
		 *        <code>null</code> for a read-only entry
		 */
		public function BlendModeInspectorEntry(title:String, getterFunc:Function, setterFunc:Function = null)
		{
			// no setter for a read-only entry
			super(title, BLEND_MODE_ITEMS,
				function():String
				{
					return getterFunc();
				},
				setterFunc == null ? null : function(object:Object):void
				{
					setterFunc(object.value);
				}
			);
		}
	}
}