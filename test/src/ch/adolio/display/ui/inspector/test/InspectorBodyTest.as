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
	import ch.adolio.display.ui.inspector.panel.DefaultInspectorBody;
	import ch.adolio.display.ui.inspector.panel.InspectorBody;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import starling.display.DisplayObject;
	import starling.display.DisplayObjectContainer;
	import starling.display.Quad;

	/**
	 * Entries management of bodies, with & without entries container.
	 */
	public class InspectorBodyTest implements ITest
	{
		public function execute():void
		{
			testBodyWithoutContainer();
			testDefaultBody();
		}

		private function testBodyWithoutContainer():void
		{
			// a body showing its content its own way, without entries container
			var body:InspectorBody = new InspectorBody(null);
			var entries:Vector.<DisplayObject> = addEntries(body);

			// an entry without name
			var unnamedEntry:Quad = new Quad(10, 10);
			DisposalProbe.watch(unnamedEntry);
			body.addEntry(unnamedEntry);
			entries.push(unnamedEntry);

			try
			{
				// sorted regardless of the case, an entry without name first
				body.sortEntriesAlphabetically();
				Assert.isTrue(namesOf(body.entries) == ",a,B,c", "Entries sorted: " + namesOf(body.entries));

				body.removeEntries(true);
				Assert.equalsInt(body.entries.length, 0, "Entries removed");
				for each (var entry:DisplayObject in entries)
					Assert.isTrue(DisposalProbe.isDisposed(entry), "Entry disposed: " + entry.name);
			}
			finally
			{
				body.dispose();
			}
		}

		private function testDefaultBody():void
		{
			var body:TestDefaultBody = new TestDefaultBody();
			var entries:Vector.<DisplayObject> = addEntries(body);
			try
			{
				// the entries & their display are sorted, the other children of the container staying first
				body.sortEntriesAlphabetically();
				Assert.isTrue(namesOf(body.entries) == "a,B,c", "Entries sorted: " + namesOf(body.entries));
				Assert.isTrue(namesOf(childrenOf(body.container)) == "header,a,B,c", "Entries shown sorted: " + namesOf(childrenOf(body.container)));

				// only the entries are removed, without disposal unless asked
				body.removeEntries();
				Assert.equalsInt(body.entries.length, 0, "Entries removed");
				Assert.isTrue(namesOf(childrenOf(body.container)) == "header", "Other children kept: " + namesOf(childrenOf(body.container)));
				for each (var entry:DisplayObject in entries)
				{
					Assert.isNull(entry.parent, "Entry not shown anymore: " + entry.name);
					Assert.isFalse(DisposalProbe.isDisposed(entry), "Entry not disposed: " + entry.name);
				}
			}
			finally
			{
				for each (var removedEntry:DisplayObject in entries)
					removedEntry.dispose();

				body.dispose();
			}
		}

		private static function addEntries(body:InspectorBody):Vector.<DisplayObject>
		{
			var entries:Vector.<DisplayObject> = new Vector.<DisplayObject>();
			for each (var name:String in ["c", "B", "a"])
			{
				var entry:Quad = new Quad(10, 10);
				entry.name = name;
				DisposalProbe.watch(entry);
				body.addEntry(entry);
				entries.push(entry);
			}

			return entries;
		}

		private static function childrenOf(container:DisplayObjectContainer):Vector.<DisplayObject>
		{
			var children:Vector.<DisplayObject> = new Vector.<DisplayObject>();
			for (var i:int = 0; i < container.numChildren; i++)
				children.push(container.getChildAt(i));

			return children;
		}

		private static function namesOf(objects:Vector.<DisplayObject>):String
		{
			var names:Array = [];
			for each (var object:DisplayObject in objects)
				names.push(object.name);

			return names.join();
		}
	}
}

import ch.adolio.display.ui.inspector.panel.DefaultInspectorBody;
import starling.display.DisplayObjectContainer;
import starling.display.Quad;

/** Default body with a header shown in its entries container, before the entries. */
class TestDefaultBody extends DefaultInspectorBody
{
	public function TestDefaultBody()
	{
		super(null);

		var header:Quad = new Quad(10, 10);
		header.name = "header";
		_entriesContainer.addChild(header);
	}

	public function get container():DisplayObjectContainer
	{
		return _entriesContainer;
	}
}
