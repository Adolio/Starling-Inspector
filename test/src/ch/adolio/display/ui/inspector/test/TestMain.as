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
	import ch.adolio.test.TestResult;
	import ch.adolio.test.TestsResult;
	import ch.adolio.test.TestsRunner;
	import flash.desktop.NativeApplication;
	import flash.display.Sprite;
	import flash.events.UncaughtErrorEvent;
	import starling.core.Starling;
	import starling.events.Event;

	/**
	 * Starts Starling, then runs the synchronous tests, then the asynchronous ones, then exits with code 1 if a test
	 * failed, 0 otherwise.
	 *
	 * <p>Starling is never started: the tests validate the Feathers components they check, and nothing is rendered.</p>
	 */
	public class TestMain extends Sprite
	{
		private var _starling:Starling;
		private var _testsRunner:TestsRunner = new TestsRunner();

		public function TestMain()
		{
			// an uncaught error would open a dialog that the hidden window never closes
			loaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, onUncaughtError);

			_starling = new Starling(TestRoot, stage);
			_starling.addEventListener(Event.ROOT_CREATED, onRootCreated);
		}

		private function onUncaughtError(e:UncaughtErrorEvent):void
		{
			e.preventDefault();
			trace("Uncaught error, tests aborted. Error: " + (e.error is Error ? (e.error as Error).getStackTrace() : e.error));
			NativeApplication.nativeApplication.exit(1);
		}

		private function onRootCreated(e:Event):void
		{
			try
			{
				(_starling.root as TestRoot).setup();
			}
			catch (error:Error)
			{
				trace("Test environment setup failed. Error: " + error.getStackTrace());
				NativeApplication.nativeApplication.exit(1);
				return;
			}

			setupTests();

			var testsResult:TestsResult = _testsRunner.runTests();
			_testsRunner.runTestsAsync(function(asyncTestsResult:TestsResult):void
			{
				for each (var result:TestResult in asyncTestsResult.results)
					testsResult.results.push(result);

				printResults(testsResult);
				NativeApplication.nativeApplication.exit(testsResult.failedTestsCount > 0 ? 1 : 0);
			});
		}

		private function setupTests():void
		{
			// synchronous tests
			_testsRunner.addTest(new InspectionUtilsTest());
			_testsRunner.addTest(new ColorConversionTest());
			_testsRunner.addTest(new ColorSelectorPanelTest());
			_testsRunner.addTest(new InspectorPanelTest());
			_testsRunner.addTest(new InspectorBodyTest());
			_testsRunner.addTest(new InspectorPanelPlacementTest());
			_testsRunner.addTest(new SimpleEntriesTest());
			_testsRunner.addTest(new SliderInspectorEntryTest());
			_testsRunner.addTest(new PickerListInspectorEntryTest());
			_testsRunner.addTest(new ColorInspectorEntryTest());
			_testsRunner.addTest(new TextureInspectorEntryTest());
			_testsRunner.addTest(new TexturePreviewPanelTest());
			_testsRunner.addTest(new ObjectInspectorPanelTest());
			_testsRunner.addTest(new DisplayListInspectorPanelTest());
			_testsRunner.addTest(new InspectorTabPanelTest());
			_testsRunner.addTest(new AssetManagerTextureImportPanelTest());
			_testsRunner.addTest(new AssetManagerTexturesPickerPanelTest());
			_testsRunner.addTest(new AssetManagerTextureListItemTest());
			_testsRunner.addTest(new SharedPanelsTest());
			_testsRunner.addTest(new ConfigurationTest());

			// asynchronous tests, given time to finish on a loaded machine
			_testsRunner.asyncTestTimeout = 60000;
			_testsRunner.addTestAsync(new AssetManagerTextureImportFileTest());
		}

		private function printResults(testsResult:TestsResult):void
		{
			trace("----------------------------");
			var failedTestsCount:uint = testsResult.failedTestsCount;
			if (failedTestsCount > 0)
				trace(failedTestsCount + " / " + testsResult.results.length + " test(s) failed.");
			else
				trace("All " + testsResult.results.length + " test(s) passed.");
		}
	}
}
