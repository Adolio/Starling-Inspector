// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.ui.inspector.test
{
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import feathers.themes.MinimalDesktopTheme;
	import starling.display.Sprite;

	/**
	 * Starling root of the test application.
	 *
	 * <p>It holds the inspector root layer shared by all the tests. A test removes the panels & entries it adds to
	 * it, and never disposes the layer: the object inspector singleton lives in it.</p>
	 */
	public class TestRoot extends Sprite
	{
		private var _inspectorLayer:Sprite;

		/** Sets the Feathers theme & the inspector root layer up. */
		public function setup():void
		{
			// the inspector relies on a theme to size its components
			new MinimalDesktopTheme();

			_inspectorLayer = new Sprite();
			addChild(_inspectorLayer);
			InspectorConfiguration.ROOT_LAYER = _inspectorLayer;
		}
	}
}
