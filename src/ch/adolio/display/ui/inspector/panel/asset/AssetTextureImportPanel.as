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
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import ch.adolio.display.ui.inspector.entry.ActionInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.CheckInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.LabelInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.SliderInspectorEntry;
	import ch.adolio.display.ui.inspector.panel.InspectorPanel;
	import flash.display.Bitmap;
	import flash.display.Loader;
	import flash.display3D.Context3DTextureFormat;
	import flash.events.Event;
	import flash.events.IOErrorEvent;
	import flash.filesystem.File;
	import flash.filesystem.FileMode;
	import flash.filesystem.FileStream;
	import flash.net.FileFilter;
	import flash.system.LoaderContext;
	import flash.utils.ByteArray;
	import org.osflash.signals.Signal;
	import starling.assets.AssetManager;
	import starling.textures.Texture;

	/**
	 * Importation of an image file as a texture of an asset manager.
	 *
	 * <p>The panel is made for one importation: closing it, by the user or once a texture is imported, disposes it.</p>
	 */
	public class AssetTextureImportPanel extends InspectorPanel
	{
		private var _assetsManager:AssetManager;

		private var _texturePot:Boolean;
		private var _powerOfTwoOnly:Boolean;
		private var _textureScale:Number = InspectorConfiguration.TEXTURE_IMPORT_SCALE_DEFAULT;
		private var _textureMipmaps:Boolean;
		private var _textureFormat:String = Context3DTextureFormat.BGRA;

		private var _currentFileRef:File;
		private var _loader:Loader;
		private var _loadingFile:File;
		private var _importErrorMessage:String;

		private var _importErrorEntry:LabelInspectorEntry;

		/**
		 * Dispatched with the imported texture & its alias, before the panel closes:
		 * <code>function(texture:Texture, alias:String):void</code>.
		 */
		public var textureImported:Signal = new Signal(Texture, String); // texture, alias

		/**
		 * Creates a panel importing a texture into an asset manager.
		 *
		 * @param assetsManager The asset manager receiving the texture
		 * @param powerOfTwoOnly Whether only power of two textures can be imported
		 */
		public function AssetTextureImportPanel(assetsManager:AssetManager, powerOfTwoOnly:Boolean = false)
		{
			_assetsManager = assetsManager;
			_powerOfTwoOnly = powerOfTwoOnly;
			_texturePot = powerOfTwoOnly;

			super(true, true);

			// setup title
			title = "Texture importation";
		}

		override protected function createEntries():void
		{
			addSeparatorEntry("Options");

			addEntry(new CheckInspectorEntry("Generate mipmaps?",
				function():Boolean { return _textureMipmaps; },
				function(value:Boolean):void { _textureMipmaps = value; }
			));

			addEntry(new CheckInspectorEntry("Is power of two?",
				function():Boolean { return _texturePot; },
				_powerOfTwoOnly ? null : function(value:Boolean):void { _texturePot = value; }
			));

			addSeparatorEntry("Source file");

			addEntry(new SliderInspectorEntry("Scale",
				function():Number { return _textureScale; },
				function(value:Number):void { _textureScale = value; },
				InspectorConfiguration.TEXTURE_IMPORT_SCALE_MIN, InspectorConfiguration.TEXTURE_IMPORT_SCALE_MAX, InspectorConfiguration.TEXTURE_IMPORT_SCALE_STEP
			));

			addEntry(new ActionInspectorEntry("Select a file",
				function():void { selectFile(); }
			));

			_importErrorEntry = new LabelInspectorEntry("", function():String { return _importErrorMessage; });
			addEntry(_importErrorEntry);
		}

		//---------------------------------------------------------------------
		//-- Texture importation management
		//---------------------------------------------------------------------

		private function selectFile():void
		{
			releaseFileSelection();

			_currentFileRef = new File();
			_currentFileRef.addEventListener(flash.events.Event.SELECT, onFileSelected);
			_currentFileRef.addEventListener(flash.events.Event.CANCEL, onFileSelectionCanceled);
			_currentFileRef.browse([new FileFilter("Image", "*.png;*.jpg;*.gif")]);
		}

		private function releaseFileSelection():void
		{
			if (!_currentFileRef)
				return;

			_currentFileRef.removeEventListener(flash.events.Event.SELECT, onFileSelected);
			_currentFileRef.removeEventListener(flash.events.Event.CANCEL, onFileSelectionCanceled);
			_currentFileRef = null;
		}

		private function onFileSelectionCanceled(e:flash.events.Event):void
		{
			releaseFileSelection();
		}

		private function onFileSelected(e:flash.events.Event):void
		{
			var file:File = _currentFileRef;
			releaseFileSelection();

			importFile(file);
		}

		/**
		 * Imports an image file (PNG, JPEG or GIF) as a texture of the asset manager, named after the file without its
		 * extension, once the file is loaded (see <code>importBitmap</code>).
		 *
		 * <p>The import is refused, with the reason shown in the panel, when the file cannot be read or is not an image,
		 * and for the reasons of <code>importBitmap</code>. The image is loaded from the content of the file without
		 * allowing code, so that a file which is not an image never runs.</p>
		 *
		 * @param file The image file to import
		 */
		public function importFile(file:File):void
		{
			// reset error & any loading in progress
			showImportError("");
			releaseLoader();

			// read the file
			var bytes:ByteArray = new ByteArray();
			var stream:FileStream = new FileStream();
			try
			{
				stream.open(file, FileMode.READ);
				stream.readBytes(bytes);
			}
			catch (error:Error)
			{
				showImportError("ERROR: '" + file.name + "' cannot be read!");
				return;
			}
			finally
			{
				stream.close();
			}

			// load the image from the content
			_loadingFile = file;
			_loader = new Loader();
			_loader.contentLoaderInfo.addEventListener(flash.events.Event.COMPLETE, onLoadingCompleted);
			_loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, onLoadingFailed);

			var context:LoaderContext = new LoaderContext();
			context.allowCodeImport = false;
			try
			{
				_loader.loadBytes(bytes, context);
			}
			catch (error:Error)
			{
				// code content (SWF) refused
				refuseLoadingFile();
			}
		}

		private function onLoadingCompleted(e:flash.events.Event):void
		{
			var bitmap:Bitmap = _loader.content as Bitmap;
			if (!bitmap)
			{
				refuseLoadingFile();
				return;
			}

			// the file name without extension is the alias of the texture
			var fileName:String = _loadingFile.name;
			var extensionIndex:int = fileName.lastIndexOf(".");
			releaseLoader();

			importBitmap(bitmap, extensionIndex > 0 ? fileName.substr(0, extensionIndex) : fileName);
		}

		private function onLoadingFailed(e:IOErrorEvent):void
		{
			refuseLoadingFile();
		}

		private function refuseLoadingFile():void
		{
			showImportError("ERROR: '" + _loadingFile.name + "' is not a supported image!");
			releaseLoader();
		}

		private function releaseLoader():void
		{
			if (!_loader)
				return;

			_loader.contentLoaderInfo.removeEventListener(flash.events.Event.COMPLETE, onLoadingCompleted);
			_loader.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR, onLoadingFailed);
			_loader = null;
			_loadingFile = null;
		}

		/**
		 * Imports a bitmap as a texture of the asset manager, with the options of the panel, then closes the panel.
		 *
		 * <p>The import is refused, with the reason shown in the panel, when the bitmap size is not a power of two
		 * while required, exceeds the maximum texture size, or when the asset manager already has a texture of that
		 * alias.</p>
		 *
		 * @param bitmap The bitmap to import
		 * @param alias The name of the texture in the asset manager
		 * @return Whether the texture was imported
		 */
		public function importBitmap(bitmap:Bitmap, alias:String):Boolean
		{
			// reset error
			showImportError("");

			// check POT
			if (_texturePot && (!isPowerOfTwo(bitmap.width) || !isPowerOfTwo(bitmap.height)))
			{
				showImportError("ERROR: Texture size is not POT!");
				return false;
			}

			// check size
			if (bitmap.width > Texture.maxSize || bitmap.height > Texture.maxSize)
			{
				showImportError("ERROR: Texture size is too big! Max size: " + Texture.maxSize);
				return false;
			}

			// check alias, since the asset manager disposes the texture an alias refers to when it is reused
			if (_assetsManager.getTexture(alias) != null)
			{
				showImportError("ERROR: A texture named '" + alias + "' already exists!");
				return false;
			}

			// create a texture from the bitmap & register it
			var texture:Texture = Texture.fromBitmap(bitmap, _textureMipmaps, false, _textureScale, _textureFormat, _texturePot);
			_assetsManager.addAsset(alias, texture);

			// done, notified before the panel is closed & disposed
			textureImported.dispatch(texture, alias);
			close();
			return true;
		}

		/** Always disposes the panel. */
		override public function close(dispose:Boolean = false):void
		{
			super.close(true);
		}

		override public function dispose():void
		{
			// release the listeners of a file selection or a loading in progress & of the importation
			releaseFileSelection();
			releaseLoader();
			textureImported.removeAll();

			super.dispose();
		}

		/** The reason why the last import was refused, empty when it was not. */
		public function get importErrorMessage():String
		{
			return _importErrorMessage;
		}

		private function showImportError(message:String):void
		{
			_importErrorMessage = message;
			_importErrorEntry.refresh();
		}

		/** Returns whether a size is a power of two. */
		public static function isPowerOfTwo(x:uint):Boolean
		{
			return (x & (x - 1)) == 0;
		}
	}
}