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
	import ch.adolio.display.ui.inspector.panel.asset.AssetManagerTextureImportPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ScenariosTestAsync;
	import flash.display.BitmapData;
	import flash.display.PNGEncoderOptions;
	import flash.filesystem.File;
	import flash.filesystem.FileMode;
	import flash.filesystem.FileStream;
	import flash.geom.Rectangle;
	import flash.utils.ByteArray;
	import flash.utils.getTimer;
	import starling.assets.AssetManager;
	import starling.textures.Texture;

	/**
	 * Importation of image files as textures, without the file selection.
	 */
	public class AssetManagerTextureImportFileTest extends ScenariosTestAsync
	{
		private static const LOADING_TIMEOUT:int = 20000; // milliseconds, for a loaded machine

		private var _assetManager:AssetManager;
		private var _directory:File;
		private var _importedAliases:Array = [];

		override public function executeAsync(onSuccess:Function, onFail:Function):void
		{
			_assetManager = new AssetManager();
			_assetManager.verbose = false;

			// files in a folder whose path has spaces & accents
			_directory = File.createTempDirectory().resolvePath("textures é");
			_directory.createDirectory();

			super.executeAsync(function():void { release(); onSuccess(); }, function(error:Error):void { release(); onFail(error); });
		}

		private function release():void
		{
			_assetManager.purge();
			_directory.parent.deleteDirectory(true);
		}

		override protected function createScenarios():Array
		{
			return [testImage, testFileWithoutExtension, testUnknownContent, testCode, testMissingFile, testClosedWhileLoading];
		}

		private function testImage(next:Function):void
		{
			var panel:AssetManagerTextureImportPanel = createPanel();
			panel.importFile(writeImage("bush é.png"));
			waitFor(function():Boolean { return _importedAliases.length > 0 || panel.importErrorMessage; }, function():void
			{
				Assert.isTrue(_importedAliases.join() == "bush é", "Image imported under the file name: " + _importedAliases.join() + panel.importErrorMessage);
				Assert.isNotNull(_assetManager.getTexture("bush é"), "Texture registered");
				Assert.isTrue(panel.isDisposed, "Panel disposed after importation");
				next();
			});
		}

		private function testFileWithoutExtension(next:Function):void
		{
			var panel:AssetManagerTextureImportPanel = createPanel();
			panel.importFile(writeImage("tree"));
			waitFor(function():Boolean { return _importedAliases.length > 0 || panel.importErrorMessage; }, function():void
			{
				Assert.isTrue(_importedAliases.join() == "tree", "File without extension imported under its name: " + _importedAliases.join() + panel.importErrorMessage);
				next();
			});
		}

		private function testUnknownContent(next:Function):void
		{
			var bytes:ByteArray = new ByteArray();
			bytes.writeUTFBytes("Not an image");
			checkRefusedFile(writeFile("text.png", bytes), "text.png", next);
		}

		private function testCode(next:Function):void
		{
			// a SWF file disguised as an image, which would run its code if loaded as a SWF
			var file:File = _directory.resolvePath("code.png");
			File.applicationDirectory.resolvePath("Starling-Inspector-Test.swf").copyTo(file, true);
			checkRefusedFile(file, "code.png", next);
		}

		private function testMissingFile(next:Function):void
		{
			checkRefusedFile(_directory.resolvePath("missing.png"), "missing.png", next);
		}

		private function testClosedWhileLoading(next:Function):void
		{
			// a panel closed (& disposed, as by its close button) during the loading imports nothing
			var panel:AssetManagerTextureImportPanel = createPanel();
			panel.importFile(writeImage("flower.png"));
			panel.close(true);
			defer(function():void
			{
				Assert.isTrue(_importedAliases.join() == "", "No importation notified: " + _importedAliases.join());
				Assert.isNull(_assetManager.getTexture("flower"), "No texture registered");
				next();
			}, 500);
		}

		private function checkRefusedFile(file:File, fileName:String, next:Function):void
		{
			var panel:AssetManagerTextureImportPanel = createPanel();
			panel.importFile(file);
			waitFor(function():Boolean { return _importedAliases.length > 0 || panel.importErrorMessage; }, function():void
			{
				try
				{
					Assert.isTrue(panel.importErrorMessage.indexOf(fileName) != -1, "Error naming the file: " + panel.importErrorMessage);
					Assert.isTrue(_importedAliases.join() == "", "No importation notified: " + _importedAliases.join());
					Assert.isNull(_assetManager.getTexture(fileName.substr(0, fileName.lastIndexOf("."))), "No texture registered");
					Assert.isFalse(panel.isDisposed, "Panel kept open & usable");
				}
				finally
				{
					panel.removeFromParent(true);
				}

				next();
			});
		}

		/** Runs a block once a condition is met, failing the test when it is not met in time. */
		private function waitFor(condition:Function, block:Function):void
		{
			var startTime:int = getTimer();
			var check:Function = function():void
			{
				if (condition())
					block();
				else if (getTimer() - startTime > LOADING_TIMEOUT)
					throw new Error("Loading not finished after " + LOADING_TIMEOUT + " ms.");
				else
					defer(check, 20);
			};

			defer(check);
		}

		private function createPanel():AssetManagerTextureImportPanel
		{
			_importedAliases.length = 0;
			var panel:AssetManagerTextureImportPanel = new AssetManagerTextureImportPanel(_assetManager, false);
			panel.textureImported.add(function(texture:Texture, alias:String):void { _importedAliases.push(alias); });
			InspectorConfiguration.ROOT_LAYER.addChild(panel);
			return panel;
		}

		private function writeImage(fileName:String):File
		{
			var bitmapData:BitmapData = new BitmapData(4, 4, true, 0xff00ff00);
			var bytes:ByteArray = bitmapData.encode(new Rectangle(0, 0, 4, 4), new PNGEncoderOptions());
			bitmapData.dispose();
			return writeFile(fileName, bytes);
		}

		private function writeFile(fileName:String, bytes:ByteArray):File
		{
			var file:File = _directory.resolvePath(fileName);
			var stream:FileStream = new FileStream();
			stream.open(file, FileMode.WRITE);
			stream.writeBytes(bytes);
			stream.close();
			return file;
		}
	}
}
