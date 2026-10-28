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
	import ch.adolio.display.ui.inspector.panel.TexturePreviewPanel;
	import ch.adolio.display.ui.inspector.panel.asset.AssetManagerTexturesPickerPanel;
	import feathers.controls.Button;
	import feathers.controls.Label;
	import flash.geom.Point;
	import starling.assets.AssetManager;
	import starling.display.Image;
	import starling.events.Event;
	import starling.events.Touch;
	import starling.events.TouchEvent;
	import starling.events.TouchPhase;
	import starling.textures.Texture;

	/**
	 * Entry showing a texture: a preview opening a larger preview panel when tapped, a button selecting a texture of an
	 * asset manager & an optional button requesting the inspection of the texture.
	 */
	public class TextureInspectorEntry extends InspectorEntry
	{
		private var _assetManager:AssetManager;
		private var _titleLabel:Label;
		private var _loadFromAssetManagerButton:Button;
		private var _inspectButton:Button;
		private var _getterFunc:Function; // return starling.textures.Texture
		private var _setterFunc:Function; // set starling.textures.Texture
		private var _inspectRequestFunc:Function;

		private var _texturePreview:Image;
		private var _previewSize:Number = InspectorConfiguration.TEXTURE_ENTRY_PREVIEW_SIZE;
		private var _texture:Texture;
		private var _textureAlias:String;
		private var _texturePreviewPanel:TexturePreviewPanel;
		private static var _touchLocation:Point = new Point();
		/** Whether the texture picker only lists power of two textures. */
		public var forcePotTexture:Boolean = false;

		/**
		 * Creates a texture entry.
		 *
		 * @param title The title of the entry
		 * @param assetManager The asset manager whose textures can be selected, <code>null</code> to disable the
		 *        selection
		 * @param getterFunc Returns the texture: <code>function():Texture</code>
		 * @param setterFunc Applies a texture selected by the user: <code>function(value:Texture):void</code>,
		 *        <code>null</code> to disable the selection
		 * @param forcePotTexture Whether the texture picker only lists power of two textures
		 * @param inspectRequestFunc Inspects the texture when the inspect button is triggered:
		 *        <code>function(value:Texture):void</code>, <code>null</code> to hide the button
		 */
		public function TextureInspectorEntry(title:String, assetManager:AssetManager, getterFunc:Function, setterFunc:Function, forcePotTexture:Boolean = false, inspectRequestFunc:Function = null)
		{
			_title = title;
			_assetManager = assetManager;
			_getterFunc = getterFunc;
			_setterFunc = setterFunc;
			this.forcePotTexture = forcePotTexture;
			_inspectRequestFunc = inspectRequestFunc;

			_titleLabel = new Label();
			_titleLabel.styleName = InspectorConfiguration.STYLE_NAME_LABEL_ENTRY_TITLE;
			_titleLabel.text = title;
			_titleLabel.toolTip = title;

			if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				_titleLabel.height = _preferredHeight;

			_titleLabel.validate();
			addChild(_titleLabel);

			_loadFromAssetManagerButton = new Button();
			_loadFromAssetManagerButton.styleName = InspectorConfiguration.STYLE_NAME_BUTTON;
			_loadFromAssetManagerButton.label = "Select";
			_loadFromAssetManagerButton.isEnabled = setterFunc != null && _assetManager != null;
			_loadFromAssetManagerButton.validate();
			addChild(_loadFromAssetManagerButton);

			// enabled with a texture, see refreshPreview
			_inspectButton = new Button();
			_inspectButton.styleName = InspectorConfiguration.STYLE_NAME_BUTTON;
			_inspectButton.label = "Inspect";
			_inspectButton.visible = _inspectRequestFunc != null;
			_inspectButton.validate();
			addChild(_inspectButton);

			_texture = _getterFunc();
			createImage();
			refreshPreview();
		}

		//---------------------------------------------------------------------
		//-- Event handlers
		//---------------------------------------------------------------------

		override protected function onAddedToStage(e:starling.events.Event):void
		{
			super.onAddedToStage(e);

			_texturePreview.addEventListener(TouchEvent.TOUCH, onPreviewImageTouched);
			_loadFromAssetManagerButton.addEventListener(starling.events.Event.TRIGGERED, onLoadFromAssetManagerButtonTriggered);
			_inspectButton.addEventListener(starling.events.Event.TRIGGERED, onInspectButtonTriggered);

			refresh();
		}

		override protected function onRemovedFromStage(e:starling.events.Event):void
		{
			super.onRemovedFromStage(e);

			_texturePreview.removeEventListener(TouchEvent.TOUCH, onPreviewImageTouched);
			_loadFromAssetManagerButton.removeEventListener(starling.events.Event.TRIGGERED, onLoadFromAssetManagerButtonTriggered);
			_inspectButton.removeEventListener(starling.events.Event.TRIGGERED, onInspectButtonTriggered);
		}

		override public function refresh():void
		{
			_texture = _getterFunc();
			_textureAlias = getTextureAlias(_texture);

			refreshPreview();
		}

		/**
		 * Shows the current texture in the preview & in the preview panel, which is disposed without texture, and
		 * enables the inspect button only with a texture.
		 */
		public function refreshPreview():void
		{
			// only a texture can be previewed in the panel & inspected
			_texturePreview.texture = _texture;
			_texturePreview.useHandCursor = _texture != null;
			_inspectButton.isEnabled = _texture != null;

			var panel:TexturePreviewPanel = texturePreviewPanel;
			if (!panel)
				return;

			if (_texture)
				panel.setTexture(_texture, _textureAlias);
			else
				panel.close(true);
		}

		override public function dispose():void
		{
			// the preview panel shows the texture of the entry
			var panel:TexturePreviewPanel = texturePreviewPanel;
			if (panel)
				panel.close(true);

			_texturePreviewPanel = null;

			super.dispose();
		}

		private function onLoadFromAssetManagerButtonTriggered(e:starling.events.Event):void
		{
			if (_assetManager == null)
				return;

			var assetManagerTexturePicker:AssetManagerTexturesPickerPanel = new AssetManagerTexturesPickerPanel(_assetManager, forcePotTexture);
			assetManagerTexturePicker.textureSelected.add(onTextureSelected);

			// if possible, place the new panel aside the current inspector
			if (_inspector)
			{
				assetManagerTexturePicker.x = _inspector.x + _inspector.width + InspectorConfiguration.COMPONENTS_PADDING;
				assetManagerTexturePicker.y = _inspector.y;
			}

			InspectorConfiguration.ROOT_LAYER.addChild(assetManagerTexturePicker);
		}

		private function onInspectButtonTriggered(e:starling.events.Event):void
		{
			if (_texture && _inspectRequestFunc != null)
				_inspectRequestFunc(_texture);
		}

		protected function onTextureSelected(texture:Texture, textureAlias:String):void
		{
			// update texture
			_texture = texture;
			_textureAlias = textureAlias;

			// refresh entry
			refreshPreview();

			// update
			_setterFunc(_texture);
		}

		protected function onPreviewImageTouched(e:TouchEvent):void
		{
			// opened at the end of a tap on the preview, as a button would be triggered
			var touch:Touch = e.getTouch(_texturePreview, TouchPhase.ENDED);
			if (!touch || !_texturePreview.hitTest(touch.getLocation(_texturePreview, _touchLocation)))
				return;

			openTexturePreviewPanel();
		}

		/**
		 * Opens the preview panel of the texture aside the panel of the entry, or brings it in front where it is when
		 * it is open. Nothing opens without texture.
		 */
		public function openTexturePreviewPanel():void
		{
			if (!_texture)
				return;

			if (!texturePreviewPanel)
				_texturePreviewPanel = new TexturePreviewPanel(_texture, _textureAlias);

			// if possible, place the panel aside the current inspector, unless it is open
			if (_inspector && !_texturePreviewPanel.parent)
			{
				_texturePreviewPanel.x = _inspector.x + _inspector.width + InspectorConfiguration.COMPONENTS_PADDING;
				_texturePreviewPanel.y = _inspector.y;
			}

			InspectorConfiguration.ROOT_LAYER.addChild(_texturePreviewPanel);
		}

		/**
		 * The preview panel of the texture, kept once closed to be shown again, <code>null</code> before its first
		 * opening & once disposed.
		 */
		public function get texturePreviewPanel():TexturePreviewPanel
		{
			// forget a panel disposed elsewhere
			if (_texturePreviewPanel && _texturePreviewPanel.isDisposed)
				_texturePreviewPanel = null;

			return _texturePreviewPanel;
		}

		/** The name of the current texture in the asset manager, <code>null</code> when it has none. */
		public function get textureAlias():String
		{
			return _textureAlias;
		}

		/** Returns the name of a texture in the asset manager, <code>null</code> when it has none. */
		public function getTextureAlias(texture:Texture):String
		{
			if (texture == null)
				return null;

			if (_assetManager == null)
				return null;

			var textures:Vector.<Texture> = _assetManager.getTextures();
			var texturesNames:Vector.<String> = _assetManager.getTextureNames();

			var len:int = textures.length;
			for (var i:int = 0; i < len; i++)
			{
				var tex:Texture = textures[i];
				if (texture == tex)
					return texturesNames[i];
			}

			return null;
		}

		private function createImage():void
		{
			// without texture, the preview is a plain square
			_texturePreview = new Image(_texture);
			_texturePreview.width = _previewSize;
			_texturePreview.height = _previewSize;
			addChild(_texturePreview);
		}

		//---------------------------------------------------------------------
		//-- Accessors
		//---------------------------------------------------------------------

		/** The label showing the title. */
		public function get titleLabel():Label
		{
			return _titleLabel;
		}

		/** The button opening the texture picker of the asset manager. */
		public function get loadFromAssetManagerButton():Button
		{
			return _loadFromAssetManagerButton;
		}

		/** The button requesting the inspection of the texture, shown only with a request function. */
		public function get inspectButton():Button
		{
			return _inspectButton;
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

			// the preview keeps its size, the buttons share the rest equally
			var buttonsCount:int = _inspectButton.visible ? 2 : 1;
			var buttonsWidth:Number = getAvailableWidthForInputComponents() - (_texturePreview.width + InspectorConfiguration.COMPONENTS_PADDING);
			var buttonWidth:Number = Math.max((buttonsWidth - InspectorConfiguration.COMPONENTS_PADDING * (buttonsCount - 1)) / buttonsCount, 0);

			_titleLabel.width = getLabelWidth();
			_loadFromAssetManagerButton.width = buttonWidth;
			_inspectButton.width = buttonWidth;

			_titleLabel.x = _paddingLeft;
			_texturePreview.x = _titleLabel.x + _titleLabel.width + InspectorConfiguration.COMPONENTS_PADDING;
			_loadFromAssetManagerButton.x = _texturePreview.x + _texturePreview.width + InspectorConfiguration.COMPONENTS_PADDING;
			_inspectButton.x = _loadFromAssetManagerButton.x + _loadFromAssetManagerButton.width + InspectorConfiguration.COMPONENTS_PADDING;
		}

		override public function get height():Number
		{
			return _previewSize;
		}

		override public function set height(value:Number):void
		{
			// nop
		}
	}
}