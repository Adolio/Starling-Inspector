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
	import ch.adolio.display.shape.BorderedRectangle;
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import ch.adolio.display.ui.inspector.entry.CheckInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.InspectorEntry;
	import ch.adolio.display.ui.inspector.entry.LabelInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.SliderInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.TextInputInspectorEntry;
	import ch.adolio.display.ui.inspector.panel.ObjectInspectorPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import feathers.events.FeathersEventType;
	import starling.core.Starling;
	import starling.display.DisplayObject;
	import starling.display.DisplayObjectContainer;
	import starling.display.Quad;

	public class ObjectInspectorPanelTest implements ITest
	{
		private static const EPSILON:Number = 1e-9;

		private var _panel:ObjectInspectorPanel;
		private var _object:InspectedObject;

		public function execute():void
		{
			_panel = ObjectInspectorPanel.instance;
			_object = new InspectedObject();

			try
			{
				_panel.object = _object;

				testGuessedLimits();
				testEditing();
				testClosing();
				testFailingMembers();
				testStageMembers();
				testDisposal();
			}
			finally
			{
				if (!_panel.isDisposed)
					_panel.close();
			}
		}

		private function testGuessedLimits():void
		{
			// numbers: a tenth & ten times the value, without clamping
			var ratioEntry:SliderInspectorEntry = findEntry("ratio") as SliderInspectorEntry;
			assertLimits(ratioEntry, 0.2, 20, 0.198, "ratio");
			Assert.isFalse(ratioEntry.isValueClampingEnabled, "Guessed limits not clamped");

			// integers: five times the value on each side
			assertLimits(findEntry("count") as SliderInspectorEntry, -100, 100, 2, "count");

			// unsigned integers: a tenth & ten times the value
			assertLimits(findEntry("amount") as SliderInspectorEntry, 5, 500, 5, "amount");

			// alpha
			assertLimits(findEntry("alpha") as SliderInspectorEntry, 0, 1, 0.05, "alpha");

			// rotation in degrees
			var rotationEntry:SliderInspectorEntry = findEntry("rotation") as SliderInspectorEntry;
			assertLimits(rotationEntry, -180, 180, 5, "rotation");
			Assert.equalsNumber(rotationEntry.getValue(), 90, EPSILON, "Rotation shown in degrees");

			// negative numbers: ten times the value on each side, to cross zero
			assertLimits(findEntry("offset") as SliderInspectorEntry, -50, 50, 1, "offset");

			// numbers which are not finite: default limits
			assertLimits(findEntry("unknown") as SliderInspectorEntry, -100, 100, 2, "unknown");
			assertLimits(findEntry("unlimited") as SliderInspectorEntry, -100, 100, 2, "unlimited");

			// integers: whole steps, limits within the type range
			assertLimits(findEntry("small") as SliderInspectorEntry, -15, 15, 1, "small");
			var smallestEntry:SliderInspectorEntry = findEntry("smallest") as SliderInspectorEntry;
			assertLimits(smallestEntry, int.MIN_VALUE, int.MAX_VALUE, Math.round((Number(int.MAX_VALUE) - int.MIN_VALUE) / 100), "smallest");
			Assert.equalsNumber(smallestEntry.getValue(), int.MIN_VALUE, 0, "Smallest integer value");
			var largestEntry:SliderInspectorEntry = findEntry("largest") as SliderInspectorEntry;
			assertLimits(largestEntry, Math.round(uint.MAX_VALUE / 10), uint.MAX_VALUE, Math.round((uint.MAX_VALUE - Math.round(uint.MAX_VALUE / 10)) / 100), "largest");
			Assert.equalsNumber(largestEntry.getValue(), uint.MAX_VALUE, 0, "Largest unsigned integer value");

			// metadata, with inverted limits
			assertLimits(findEntry("tuned") as SliderInspectorEntry, 1, 3, 0.5, "tuned");
			assertLimits(findEntry("invertedTuned") as SliderInspectorEntry, 1, 3, 0.5, "invertedTuned");
		}

		private function testEditing():void
		{
			(findEntry("flag") as CheckInspectorEntry).check.isSelected = false;
			Assert.isFalse(_object.flag, "Boolean applied");

			var ratioEntry:SliderInspectorEntry = findEntry("ratio") as SliderInspectorEntry;
			ratioEntry.valueTextInput.text = "4";
			ratioEntry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
			Assert.equalsNumber(_object.ratio, 4, EPSILON, "Number applied");

			var countEntry:SliderInspectorEntry = findEntry("count") as SliderInspectorEntry;
			countEntry.valueTextInput.text = "-30";
			countEntry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
			Assert.equalsInt(_object.count, -30, "Integer applied");

			(findEntry("label") as TextInputInspectorEntry).textInput.text = "changed";
			Assert.isTrue(_object.label == "changed", "String applied: " + _object.label);

			// rotation set in degrees, stored in radians
			(findEntry("rotation") as SliderInspectorEntry).slider.value = -45;
			Assert.equalsNumber(_object.rotation, -Math.PI / 4, EPSILON, "Rotation applied in radians");
		}

		private function testClosing():void
		{
			// the inspected object & its entries are released
			_panel.close();
			Assert.isNull(_panel.object, "No object after closing");
			Assert.equalsInt(_panel.body.entries.length, 0, "Entries removed after closing");
		}

		private function testFailingMembers():void
		{
			var failingObject:FailingObject = new FailingObject();
			try
			{
				// a member which cannot be read is shown with the reason, the others are inspected
				_panel.object = failingObject;
				var unreadableEntry:LabelInspectorEntry = findEntry("unreadable") as LabelInspectorEntry;
				Assert.isNotNull(unreadableEntry, "Unreadable member shown as a label");
				Assert.isTrue(unreadableEntry.valueLabel.text.indexOf("Unreadable member") != -1, "Read error shown: " + unreadableEntry.valueLabel.text);
				Assert.isTrue(findEntry("plain") is SliderInspectorEntry, "Other members inspected");

				// a member which cannot be read anymore keeps its last value
				var unstableEntry:SliderInspectorEntry = findEntry("unstable") as SliderInspectorEntry;
				failingObject.unstableValue = 3;
				_panel.updateEntries();
				Assert.equalsNumber(unstableEntry.getValue(), 3, 0, "Unstable member refreshed");
				failingObject.areReadsFailing = true;
				_panel.updateEntries();
				Assert.equalsNumber(unstableEntry.getValue(), 3, 0, "Last value kept when the member cannot be read");

				// a rejected value is not kept by the entry
				var rejectingEntry:SliderInspectorEntry = findEntry("rejecting") as SliderInspectorEntry;
				rejectingEntry.valueTextInput.text = "9";
				rejectingEntry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
				Assert.equalsNumber(failingObject.rejectingValue, 5, 0, "Rejected value not applied");
				Assert.equalsNumber(rejectingEntry.getValue(), 5, 0, "Entry back to the value of the object");
			}
			finally
			{
				_panel.close();
			}
		}

		private function testStageMembers():void
		{
			try
			{
				// the transformations of the stage cannot be set
				_panel.object = Starling.current.stage;
				for each (var fieldName:String in ["x", "y", "width", "height", "scale", "scaleX", "scaleY", "rotation", "skewX", "skewY"])
				{
					var entry:SliderInspectorEntry = findEntry(fieldName) as SliderInspectorEntry;
					Assert.isNotNull(entry, "Stage member '" + fieldName + "' inspected");
					Assert.isFalse(entry.isEnabled, "Stage member '" + fieldName + "' read-only");
				}

				// its other members can
				Assert.isTrue((findEntry("stageWidth") as SliderInspectorEntry).isEnabled, "Stage width editable");
			}
			finally
			{
				_panel.close();
			}
		}

		private function testDisposal():void
		{
			var quad:Quad = new Quad(10, 10);
			InspectorConfiguration.ROOT_LAYER.parent.addChildAt(quad, 0);

			try
			{
				_panel.object = quad;
				var overlay:BorderedRectangle = findChildOfType(InspectorConfiguration.ROOT_LAYER, BorderedRectangle) as BorderedRectangle;

				// disposal while on stage, as through an ancestor
				_panel.dispose();
				_panel.removeFromParent();
				Assert.isFalse(Starling.juggler.contains(_panel), "Disposed panel no longer animated");
				Assert.isNull(overlay.parent, "Overlay removed with the disposed panel");

				// a new panel replaces the disposed singleton
				var newPanel:ObjectInspectorPanel = ObjectInspectorPanel.instance;
				Assert.isFalse(newPanel == _panel, "New singleton after disposal");
				Assert.isFalse(newPanel.isDisposed, "New singleton not disposed");
				newPanel.object = quad;
				Assert.isTrue(newPanel.object == quad && newPanel.parent == InspectorConfiguration.ROOT_LAYER, "New singleton inspecting");
				newPanel.close();
			}
			finally
			{
				quad.removeFromParent(true);
			}
		}

		//---------------------------------------------------------------------
		//-- Helpers
		//---------------------------------------------------------------------

		private function findEntry(title:String):InspectorEntry
		{
			return findEntryIn(_panel, title);
		}

		private static function findEntryIn(panel:ObjectInspectorPanel, title:String):InspectorEntry
		{
			for each (var entry:DisplayObject in panel.body.entries)
			{
				if (entry is InspectorEntry && (entry as InspectorEntry).title == title)
					return entry as InspectorEntry;
			}

			return null;
		}

		private static function assertLimits(entry:SliderInspectorEntry, min:Number, max:Number, step:Number, title:String):void
		{
			Assert.equalsNumber(entry.slider.minimum, min, EPSILON, "Minimum of '" + title + "'");
			Assert.equalsNumber(entry.slider.maximum, max, EPSILON, "Maximum of '" + title + "'");
			Assert.equalsNumber(entry.slider.step, step, EPSILON, "Step of '" + title + "'");
		}

		private static function findChildOfType(container:DisplayObjectContainer, type:Class):DisplayObject
		{
			for (var i:int = 0; i < container.numChildren; i++)
			{
				if (container.getChildAt(i) is type)
					return container.getChildAt(i);
			}

			return null;
		}
	}
}
