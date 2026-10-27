// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio
{
	import starling.display.Sprite;
	import feathers.themes.MinimalDesktopTheme;

	public class StarlingMain extends Sprite
	{
		public function StarlingMain()
		{
			// Theme selection
			//new AeonDesktopTheme();
			//new MetalWorksDesktopTheme();
			new MinimalDesktopTheme();

			// Add the display list inspection scene
			addChild(new DisplayListInspectorTest());
		}
	}
}