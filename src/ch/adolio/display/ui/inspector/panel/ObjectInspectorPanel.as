// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.ui.inspector.panel
{
	import ch.adolio.display.shape.BorderedRectangle;
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import ch.adolio.display.ui.inspector.entry.ActionInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.BlendModeInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.CheckInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.ColorInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.LabelInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.ObjectReferenceInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.SliderInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.TextInputInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.TextureInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.TextureSmoothingInspectorEntry;
	import ch.adolio.utils.InspectionUtils;
	import feathers.controls.Button;
	import flash.geom.Rectangle;
	import flash.utils.describeType;
	import starling.animation.IAnimatable;
	import starling.core.Starling;
	import starling.display.DisplayObject;
	import starling.display.Stage;
	import starling.events.Event;
	import starling.filters.FilterChain;
	import starling.textures.Texture;
	import starling.utils.deg2rad;
	import starling.utils.rad2deg;

	/**
	 * Inspector panel for any Object.
	 *
	 * <p>The `Inspectable` metadata can be used for `Number` field type.
	 * Usage: `[Inspectable(min=0, max=5.0, step=0.5)]`</p>
	 */
	public class ObjectInspectorPanel extends InspectorPanel implements IAnimatable
	{
		// object
		private var _object:Object;
		private var _hasSizeBeenSetup:Boolean = false;

		// stack
		private var _objectStack:Vector.<Object> = new Vector.<Object>();
		private var _backButton:Button;

		// inspection quad
		private var _boundsIndicator:BorderedRectangle;
		private var _objectBounds:Rectangle = new Rectangle();

		// native types
		private const TYPE_BOOLEAN:String = "Boolean";
		private const TYPE_NUMBER:String = "Number";
		private const TYPE_INT:String = "int";
		private const TYPE_UINT:String = "uint";
		private const TYPE_STRING:String = "String";

		// special types
		private const TYPE_TEXTURE:String = "starling.textures::Texture";

		// access
		private const ACCESS_READ_ONLY:String = "readonly";
		private const ACCESS_READ_WRITE:String = "readwrite";
		private const ACCESS_WRITE_ONLY:String = "writeonly";

		// metadata
		private const INSPECTABLE_METADATA_NAME:String = "Inspectable";
		private const INSPECTABLE_METADATA_KEY_MIN:String = "min";
		private const INSPECTABLE_METADATA_KEY_MAX:String = "max";
		private const INSPECTABLE_METADATA_KEY_STEP:String = "step";

		// members of the Starling stage whose setters always throw
		private static const UNWRITABLE_STAGE_MEMBERS:Array = ["x", "y", "width", "height", "scale", "scaleX", "scaleY", "rotation", "skewX", "skewY", "filter"];

		// methods
		/** Names of the methods without parameter left without button. */
		public var ignoredMethods:Array = ["dispose"];

		// singleton
		private static var _instance:ObjectInspectorPanel;

		/** Shared object inspector, created at the first access, and again at the first access after its disposal. */
		static public function get instance():ObjectInspectorPanel
		{
			if (_instance == null)
				_instance = new ObjectInspectorPanel();

			return _instance;
		}

		/** Disposes the shared object inspector, when created: the next access creates a new one. */
		static public function disposeInstance():void
		{
			if (_instance)
				_instance.removeFromParent(true);
		}

		/**
		 * Creates an object inspector, navigating on its own to the referenced objects. The shared one,
		 * <code>instance</code>, is the one the display list inspector uses.
		 */
		public function ObjectInspectorPanel()
		{
			super();

			_backButton = new Button();
			_backButton.styleName = InspectorConfiguration.STYLE_NAME_PANEL_BACK_BUTTON;
			_backButton.height = _footer.height;
			_backButton.label = "Back";
			_backButton.visible = false;
			_backButton.maxHeight = _footer.height;
			_footer.addChild(_backButton);
		}

		/**
		 * The inspected object, <code>null</code> when none. Setting it inspects an object from the start of the
		 * navigation, & hides the panel for <code>null</code>.
		 */
		public function get object():Object
		{
			return _object;
		}

		public function set object(value:Object):void
		{
			inspect(value, true, false);
		}

		/**
		 * Inspects a given object, & shows the panel in the root layer.
		 *
		 * @param value The object to inspect, <code>null</code> to clear the panel & hide it
		 * @param resetStack Reset the stack (breadcrumb navigation)
		 * @param stackPreviousObject Stack the object to enable the back button and return to the previous object
		 */
		public function inspect(value:Object, resetStack:Boolean, stackPreviousObject:Boolean):void
		{
			// reset the breadcrumb
			if (resetStack)
				_objectStack.length = 0;

			// stack current object
			if (object != null && stackPreviousObject)
				_objectStack.push(object);

			// update the entity
			_object = value;

			// remove the inspection rectangle, it will be re-added just after if available
			if (_boundsIndicator)
				_boundsIndicator.removeFromParent();

			// setup panel
			if (_object)
			{
				// setup title
				title = InspectionUtils.findObjectName(_object);

				// setup entries
				setupEntries();

				// update overlay
				updateInspectionOverlay();

				// force stage re-addition to perform checks
				if (parent != null)
					removeFromParent();

				// setup & add to stage
				InspectorConfiguration.ROOT_LAYER.addChild(this);
			}
			else
			{
				// reset title
				title = "";

				// dispose all entries
				_body.removeEntries(true);

				// nothing to show without object
				removeFromParent();
			}

			// reset stack
			refreshBackButton();
		}

		override public function close(dispose:Boolean = false):void
		{
			object = null;

			super.close(dispose);
		}

		/** Releases the inspected objects. A disposed singleton is replaced by a new panel at the next access. */
		override public function dispose():void
		{
			// the panel is not removed from the stage when disposed through an ancestor
			Starling.juggler.remove(this);

			// the overlay is not a child of the panel
			if (_boundsIndicator)
			{
				_boundsIndicator.removeFromParent(true);
				_boundsIndicator = null;
			}

			// release the inspected objects
			_object = null;
			_objectStack.length = 0;

			if (_instance == this)
				_instance = null;

			super.dispose();
		}

		private function refreshBackButton():void
		{
			_backButton.visible = _objectStack.length > 0;
		}

		//---------------------------------------------------------------------
		//-- Size management
		//---------------------------------------------------------------------

		override public function setupHeightFromContent():void
		{
			// don't setup height until there are entries
			if (_body.entries.length == 0)
				return;

			super.setupHeightFromContent();
		}

		//----------------------------------------------------------------------
		//-- Entries management
		//----------------------------------------------------------------------

		private function setupEntries():void
		{
			// dispose all entries
			_body.removeEntries(true);

			// members sorted by name, then the methods
			var description:XML = describeType(_object);
			if (_object is FilterChain)
				createFilterChainEntries(description);
			else
				createMemberEntries(description);

			_body.sortEntriesAlphabetically();
			createMethodEntries(description);

			// setup size at the first inspection, then keep it from an object to another
			if (!_hasSizeBeenSetup)
			{
				setupWidth();
				setupHeight();
				_isHeightFromContent = false;
				_hasSizeBeenSetup = true;
			}
		}

		private function createFilterChainEntries(description:XML):void
		{
			// create entries from class description
			createMemberEntries(description);

			// add each filter as an inspector entry to allow inspection
			var filterChain:FilterChain = _object as FilterChain;
			for (var i:int = 0; i < filterChain.numFilters; i++)
				addObjectReferenceEntryFromObject("filter [" + i + "]", filterChain.getFilterAt(i));
		}

		private function createMemberEntries(description:XML):void
		{
			// variables
			for each (var variable:XML in description.variable)
				addMemberEntry(String(variable.@name), String(variable.@type), ACCESS_READ_WRITE, variable.metadata);

			// accessors
			for each (var accessor:XML in description.accessor)
			{
				// "write only" access is not supported
				if (accessor.@access == ACCESS_WRITE_ONLY)
				{
					trace("Unsupported access for field '"+ accessor.@name +"': " + accessor.@access);
					continue;
				}

				addMemberEntry(String(accessor.@name), String(accessor.@type), String(accessor.@access), accessor.metadata);
			}
		}

		private function createMethodEntries(description:XML):void
		{
			// methods without parameter, which are not ignored
			var methodNames:Array = [];
			for each (var method:XML in description.method)
			{
				var methodName:String = method.@name;
				if (ignoredMethods.indexOf(methodName) == -1 && method.parameter.length() == 0)
					methodNames.push(methodName);
			}

			// sorted by name
			methodNames.sort(Array.CASEINSENSITIVE);
			for each (methodName in methodNames)
				addBasicMethodEntry(methodName);
		}

		/**
		 * Adds the entry of a member of the inspected object, according to its type.
		 *
		 * <p>A member which cannot be read is shown as a label with the reason. A member which cannot be read anymore
		 * keeps showing its last value, and a value which cannot be written is replaced by the value of the object.</p>
		 */
		private function addMemberEntry(name:String, type:String, access:String, metadataList:XMLList):void
		{
			// read the member once, to show the reason when it cannot be read
			try
			{
				var value:* = _object[name];
			}
			catch (error:Error)
			{
				addReadErrorEntry(name, error);
				return;
			}

			var read:Function = createMemberReader(name, value);
			var write:Function = access == ACCESS_READ_ONLY || isUnwritableMember(name) ? null : createMemberWriter(name);

			if (type == TYPE_BOOLEAN)
				addBooleanEntry(name, read, write);
			else if (type == TYPE_NUMBER)
				addNumberEntry(name, value, read, write, metadataList);
			else if (type == TYPE_INT)
				addIntEntry(name, value, read, write);
			else if (type == TYPE_UINT)
				addUintEntry(name, value, read, write);
			else if (type == TYPE_STRING)
				addStringEntry(name, read, write);
			else if (type == TYPE_TEXTURE)
				addTextureEntry(name, read, write);
			else
				addObjectReferenceEntry(name, read);
		}

		/** Returns a reader of a member, which keeps returning the last value read when the member cannot be read. */
		private function createMemberReader(name:String, value:*):Function
		{
			var lastValue:* = value;
			return function():*
			{
				try
				{
					lastValue = _object[name];
				}
				catch (error:Error)
				{
					trace("Impossible to read the member '" + name + "': " + error.message);
				}

				return lastValue;
			};
		}

		/** Returns a writer of a member, which shows the values of the object again when the member cannot be written. */
		private function createMemberWriter(name:String):Function
		{
			return function(value:*):void
			{
				try
				{
					_object[name] = value;
				}
				catch (error:Error)
				{
					trace("Impossible to write the member '" + name + "': " + error.message);
					updateEntries();
				}
			};
		}

		/** Checks if a member of the inspected object can never be written, although it has a setter. */
		private function isUnwritableMember(name:String):Boolean
		{
			return _object is Stage && UNWRITABLE_STAGE_MEMBERS.indexOf(name) != -1;
		}

		private function addReadErrorEntry(name:String, error:Error):void
		{
			addEntry(new LabelInspectorEntry(name, function():String { return "Unreadable: " + error.message; }));
		}

		private function addBasicMethodEntry(methodName:String):void
		{
			var entry:ActionInspectorEntry = new ActionInspectorEntry("Call " + methodName+"()",
				function():void
				{
					try
					{
						_object[methodName]();
					}
					catch (e:Error)
					{
						trace("An error occurred while calling " + methodName + " on " + _object + ". Error:" + e);
					}
				}
			);

			addEntry(entry);
		}

		private function addBooleanEntry(name:String, read:Function, write:Function):void
		{
			addEntry(new CheckInspectorEntry(name, read, write));
		}

		private function addNumberEntry(name:String, value:Number, read:Function, write:Function, metadataList:XMLList):void
		{
			// guess best min, max & step
			var min:Number = -100;
			var max:Number = 100;
			var step:Number;

			// check for "alpha" keyword in name
			if (name.toLowerCase().indexOf("alpha") != -1)
			{
				min = 0;
				max = 1.0;
				step = 0.05;
			}
			// check for "rotation" and "angle" fields
			else if (name == "rotation" || name == "angle")
			{
				addRotationEntry(name, read, write); // TODO add support for metadata
				return;
			}
			else
			{
				// from a tenth to ten times a positive value, default limits when zero or not finite
				if (isFinite(value) && value > 0)
				{
					min = value / 10.0;
					max = value * 10.0;
				}
				// ten times a negative value on each side of zero, to let the value cross zero
				else if (isFinite(value) && value < 0)
				{
					min = value * 10.0;
					max = -value * 10.0;
				}

				// guess best step from min/max
				step = (max - min) / 100.0;
			}

			// override guessed values with metadata
			if (metadataList)
			{
				for each (var metadata:XML in metadataList)
				{
					if (metadata.@name == INSPECTABLE_METADATA_NAME)
					{
						for each (var metadataArg:XML in metadata.arg)
						{
							switch (metadataArg.@key.toString())
							{
								case INSPECTABLE_METADATA_KEY_MIN:
									min = Number(metadataArg.@value);
								break;
								case INSPECTABLE_METADATA_KEY_MAX:
									max = Number(metadataArg.@value);
								break;
								case INSPECTABLE_METADATA_KEY_STEP:
									step = Math.abs(Number(metadataArg.@value));
								break;
								default:
									trace("Unsupported argument '" + metadataArg.@key + "' in '" + INSPECTABLE_METADATA_NAME + "' metadata for field '" + name + "'.");
								break;
							}
						}
					}
				}

				// invert min / max if needed
				if (min > max)
				{
					var temp:Number = min;
					min = max;
					max = temp;
				}
			}

			addSliderEntry(name, read, write, min, max, step);
		}

		/** Add a rotation / angle entry. Unit will be presented in degrees but treated in radians. */
		private function addRotationEntry(name:String, read:Function, write:Function):void
		{
			addEntry(new SliderInspectorEntry(name,
				function():Number { return rad2deg(read()); },
				write == null ? null : function(value:Number):void { write(deg2rad(value)); },
				-180, 180, 5.0, false)
			);
		}

		private function addIntEntry(name:String, value:int, read:Function, write:Function):void
		{
			// guess min, max & step values: five times the value on each side of zero, within the type range
			var min:Number = Math.max(-Math.abs(value) * 5.0, int.MIN_VALUE);
			var max:Number = Math.min(Math.abs(value) * 5.0, int.MAX_VALUE);

			if (value == 0)
			{
				min = -100;
				max = 100;
			}

			var step:Number = Math.max(Math.round((max - min) / 100.0), 1);

			addSliderEntry(name, read, write, min, max, step);
		}

		private function addUintEntry(name:String, value:uint, read:Function, write:Function):void
		{
			// check for "color" keyword in name
			if (name.toLowerCase().indexOf("color") != -1)
			{
				addEntry(new ColorInspectorEntry(name, read, write));
				return;
			}

			// guess min, max & step values: from a tenth to ten times the value, within the type range
			var min:Number = Math.round(value / 10.0);
			var max:Number = Math.min(value * 10.0, uint.MAX_VALUE);

			if (value == 0)
			{
				min = 0;
				max = 100;
			}

			var step:Number = Math.max(Math.round((max - min) / 100.0), 1);

			addSliderEntry(name, read, write, min, max, step);
		}

		/** Adds a slider entry of guessed limits, which are not enforced on the typed values. */
		private function addSliderEntry(name:String, read:Function, write:Function, min:Number, max:Number, step:Number):void
		{
			var sliderEntry:SliderInspectorEntry = new SliderInspectorEntry(name, read, write, min, max, step, false);
			sliderEntry.isValueClampingEnabled = false;
			addEntry(sliderEntry);
		}

		private function addStringEntry(name:String, read:Function, write:Function):void
		{
			// check for "blendMode" keyword in name
			if (name.indexOf("blendMode") != -1)
				addEntry(new BlendModeInspectorEntry(name, read, write));
			// check for "textureSmoothing" keyword in name
			else if (name.indexOf("textureSmoothing") != -1)
				addEntry(new TextureSmoothingInspectorEntry(name, read, write));
			else
				addEntry(new TextInputInspectorEntry(name, read, write));
		}

		private function addTextureEntry(name:String, read:Function, write:Function):void
		{
			// textures are inspected as the other references, read-only ones included
			addEntry(new TextureInspectorEntry(name, null, read, write, false,
				function(value:Texture):void { inspect(value, false, true); }));
		}

		private function addObjectReferenceEntry(name:String, read:Function):void
		{
			addEntry(new ObjectReferenceInspectorEntry(name, read,
				function():void
				{
					var reference:Object = read();
					if (reference != null)
						inspect(reference, false, true);
				})
			);
		}

		private function addObjectReferenceEntryFromObject(title:String, object:Object):void
		{
			addEntry(new ObjectReferenceInspectorEntry(title,
				function():Object { return object; },
				function():void
				{
					if (object != null)
						inspect(object, false, true);
				})
			);
		}

		//----------------------------------------------------------------------
		//-- Events handlers
		//----------------------------------------------------------------------

		override protected function onAddedToStage(e:Event):void
		{
			super.onAddedToStage(e);

			Starling.juggler.add(this);
			updateInspectionOverlay();

			_backButton.addEventListener(Event.TRIGGERED, onBackButtonTriggered);
		}

		override protected function onRemovedFromStage(e:Event):void
		{
			super.onRemovedFromStage(e);

			Starling.juggler.remove(this);
			removeInspectionOverlay();

			_backButton.removeEventListener(Event.TRIGGERED, onBackButtonTriggered);
		}

		private function onBackButtonTriggered(event:Event):void
		{
			if (_objectStack.length > 0)
			{
				inspect(_objectStack.pop(), false, false);
				refreshBackButton();
			}
		}

		//----------------------------------------------------------------------
		//-- Inspection overlay for Display Object
		//----------------------------------------------------------------------

		private function updateInspectionOverlay():void
		{
			// overlay only for a display object on stage
			var displayObject:DisplayObject = _object as DisplayObject;
			if (!displayObject || !displayObject.stage)
			{
				removeInspectionOverlay();
				return;
			}

			// instantiate bounds indicator
			if (!_boundsIndicator)
			{
				_boundsIndicator = new BorderedRectangle(1, 1,
				                                         InspectorConfiguration.INSPECTED_OBJECT_BOUNDS_BODY_COLOR,
				                                         InspectorConfiguration.INSPECTED_OBJECT_BOUNDS_BORDER_SIZE,
				                                         InspectorConfiguration.INSPECTED_OBJECT_BOUNDS_BORDER_COLOR);
				_boundsIndicator.touchable = false;
				_boundsIndicator.bodyAlpha = InspectorConfiguration.INSPECTED_OBJECT_BOUNDS_BODY_ALPHA;
				_boundsIndicator.borderAlpha = InspectorConfiguration.INSPECTED_OBJECT_BOUNDS_BORDER_ALPHA;
			}

			// find the bounds in the root layer space
			try
			{
				displayObject.getBounds(InspectorConfiguration.ROOT_LAYER, _objectBounds);
				_boundsIndicator.x = _objectBounds.x;
				_boundsIndicator.y = _objectBounds.y;
				_boundsIndicator.width = _objectBounds.width;
				_boundsIndicator.height = _objectBounds.height;
			}
			catch (error:Error)
			{
				trace("Failed to setup the inspection overlay.");
				removeInspectionOverlay();
				return;
			}

			// add the bound indicator at the bottom of the root layer, below the panels
			if (_boundsIndicator.parent != InspectorConfiguration.ROOT_LAYER)
				InspectorConfiguration.ROOT_LAYER.addChildAt(_boundsIndicator, 0);
		}

		private function removeInspectionOverlay():void
		{
			if (_boundsIndicator)
				_boundsIndicator.removeFromParent();
		}

		/** Keeps the bounds overlay on the inspected display object, while the panel is on stage. */
		public function advanceTime(time:Number):void
		{
			updateInspectionOverlay();
		}
	}
}