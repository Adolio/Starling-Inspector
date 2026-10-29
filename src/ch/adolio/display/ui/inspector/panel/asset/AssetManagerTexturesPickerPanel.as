// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.ui.inspector.panel.asset
{
	import ch.adolio.display.ui.inspector.panel.InspectorPanel;
	import flash.geom.Point;
	import org.osflash.signals.Signal;
	import starling.assets.AssetManager;
	import starling.textures.Texture;

	/**
	 * Picker of a texture among the textures of an asset manager.
	 *
	 * <p>A picker is made for one selection: closing it, by the user or once a texture is selected, disposes it.</p>
	 */
	public class AssetManagerTexturesPickerPanel extends InspectorPanel
	{
		private var _assetsManager:AssetManager;
		private var _assetManagerTexturesPickerBody:AssetManagerTexturesPickerBody;

		/**
		 * Dispatched with the selected texture & its alias, before the panel closes:
		 * <code>function(texture:Texture, alias:String):void</code>.
		 */
		public var textureSelected:Signal = new Signal(Texture, String); // texture, alias

		private var _isTrackingSizeUpdate:Boolean = false;
		private static var _lastPosition:Point = new Point(NaN, NaN);
		private static var _lastSize:Point = new Point(NaN, NaN);

		/**
		 * Creates a panel picking a texture of an asset manager, at the place & size of the previous picker.
		 *
		 * @param assetsManager The asset manager whose textures are listed
		 * @param powerOfTwoTexturesOnly Whether to list only power of two textures
		 */
		public function AssetManagerTexturesPickerPanel(assetsManager:AssetManager, powerOfTwoTexturesOnly:Boolean)
		{
			super(true, true);

			// made for one selection
			disposesOnClose = true;

			_assetsManager = assetsManager;

			// setup title
			title = "Textures from Asset Manager";

			// add POT flag
			if (powerOfTwoTexturesOnly)
				title += " (POT only)";

			// replace default body
			_assetManagerTexturesPickerBody = new AssetManagerTexturesPickerBody(this, assetsManager, powerOfTwoTexturesOnly);
			_assetManagerTexturesPickerBody.textureSelected.add(onTextureSelected);
			body = _assetManagerTexturesPickerBody;

			// measure the new body
			setupHeight();

			// setup position from last panel
			if (!isNaN(_lastPosition.x))
				x = _lastPosition.x;

			if (!isNaN(_lastPosition.y))
				y = _lastPosition.y;

			// setup size from last panel
			if (!isNaN(_lastSize.x))
				width = _lastSize.x;

			if (!isNaN(_lastSize.y))
				height = _lastSize.y;

			// start tracking size update after initialization
			_isTrackingSizeUpdate = true;
		}

		/** The asset manager whose textures are listed. */
		public function get assetsManager():AssetManager
		{
			return _assetsManager;
		}

		protected function onTextureSelected(texture:Texture, textureAlias:String):void
		{
			textureSelected.dispatch(texture, textureAlias);
			close(true);
		}

		override public function dispose():void
		{
			// release the listeners of the selection
			textureSelected.removeAll();

			super.dispose();
		}

		//---------------------------------------------------------------------
		//-- Position management
		//---------------------------------------------------------------------

		override public function set x(value:Number):void
		{
			super.x = value;

			_lastPosition.x = x;
		}

		override public function set y(value:Number):void
		{
			super.y = value;

			_lastPosition.y = y;
		}

		//---------------------------------------------------------------------
		//-- Size management
		//---------------------------------------------------------------------

		override public function set width(value:Number):void
		{
			super.width = value;

			if (_isTrackingSizeUpdate)
				_lastSize.x = width;
		}

		/** The height is at least the one showing the minimum height of the body (see its <code>minHeight</code>). */
		override public function set height(value:Number):void
		{
			// the default body is replaced during the construction
			if (_assetManagerTexturesPickerBody)
				value = Math.max(value, _header.height + _assetManagerTexturesPickerBody.minHeight + _footer.height);

			super.height = value;

			if (_isTrackingSizeUpdate)
				_lastSize.y = height;
		}
	}
}