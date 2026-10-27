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
	import starling.textures.TextureSmoothing;

	/** Entry choosing a Starling texture smoothing. */
	public class TextureSmoothingInspectorEntry extends PickerListInspectorEntry
	{
		private static const TEXTURE_SMOOTHING_ITEMS:Array = [
			{ label:"None", value:TextureSmoothing.NONE },
			{ label:"Bilinear", value:TextureSmoothing.BILINEAR },
			{ label:"Trilinear", value:TextureSmoothing.TRILINEAR }
		];

		/**
		 * Creates a texture smoothing entry.
		 *
		 * @param title The title of the entry
		 * @param getterFunc Returns the texture smoothing: <code>function():String</code>
		 * @param setterFunc Applies a texture smoothing chosen by the user: <code>function(value:String):void</code>,
		 *        <code>null</code> for a read-only entry
		 */
		public function TextureSmoothingInspectorEntry(title:String, getterFunc:Function, setterFunc:Function = null)
		{
			// no setter for a read-only entry
			super(title, TEXTURE_SMOOTHING_ITEMS,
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