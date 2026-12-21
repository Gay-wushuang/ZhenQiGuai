package {
    import flash.display.*;
    import flash.events.MouseEvent;
    import flash.geom.*;
    import flash.text.*;
    import flash.filters.ColorMatrixFilter;
    import flash.filters.GlowFilter;
    import flash.utils.getTimer;
    import flash.utils.getDefinitionByName;

    public class StageView extends MovieClip {
        protected static const INK:uint = 0x09191D;
        protected static const PAPER:uint = 0xFFF1D5;
        protected static const GOLD:uint = 0xFFBF68;
        protected static const MINT:uint = 0x82DACE;
        protected static const FAINT:uint = 0xADBFBD;
        private var cache:Object = {};
        protected var targets:Object = {};
        protected var layer:Sprite;
        protected var inputLayer:Sprite;
        protected var tip:TextField;
        private var motions:Array=[];
        private var inputAfter:int;
        private var highlights:Array=[];
        private var focused:DisplayObject;
        private var idleSprites:Array=[];

        protected function clearStage():void {
            removeChildren();
            targets = {};
            layer = new Sprite();
            addChild(layer);
            inputLayer=new Sprite();
            addChild(inputLayer);
            tip = null;
            motions=[];
            inputAfter=0;
            focused=null;
            highlights=[];
            idleSprites=[];
        }

        protected function rect(x:Number,y:Number,w:Number,h:Number,c:uint=INK,a:Number=1):Shape {
            var s:Shape = new Shape();
            s.graphics.beginFill(c,a);
            s.graphics.drawRect(0,0,w,h);
            s.graphics.endFill();
            s.x=x;
            s.y=y;
            layer.addChild(s);
            return s;
        }

        protected function shade(x:int,y:int,w:int,h:int,angle:Number,strength:Number):void {
            var s:Shape=new Shape();
            var m:Matrix=new Matrix();
            m.createGradientBox(w,h,angle,x,y);
            s.graphics.beginGradientFill("linear",[0x061318,0x061318],[strength,0],[0,255],m);
            s.graphics.drawRect(x,y,w,h);
            s.graphics.endFill();
            layer.addChild(s);
        }

        protected function label(value:String,x:int,y:int,w:int,size:int=20,col:uint=PAPER,
                                 bold:Boolean=false,align:String="left",h:int=0):TextField {
            var t:TextField=new TextField();
            var fmt:TextFormat=new TextFormat("Microsoft YaHei",size,col,bold);
            fmt.align=align;
            fmt.leading=5;
            t.defaultTextFormat=fmt;
            t.selectable=t.mouseEnabled=false;
            t.multiline=t.wordWrap=h>0;
            t.width=w;
            t.height=h>0?h:size*1.6+8;
            t.x=x;
            t.y=y;
            t.text=value;
            layer.addChild(t);
            return t;
        }

        protected function bitmapDataFor(key:String):BitmapData {
            if (!cache[key]) {
                var type:Class=getDefinitionByName("Pic_"+key) as Class;
                cache[key]=new type(0,0);
            }
            return cache[key];
        }

        protected function photo(key:String,x:Number=0,y:Number=0,w:Number=1280):Bitmap {
            var b:Bitmap=new Bitmap(bitmapDataFor(key),"always",false);
            b.scaleX=b.scaleY=w/b.bitmapData.width;
            b.x=Math.round(x);
            b.y=Math.round(y);
            layer.addChild(b);
            return b;
        }

        protected function skin(key:String,x:int,y:int,w:int,h:int):Bitmap {
            var b:Bitmap=photo("ui_"+key,x,y,w);
            b.height=h;
            return b;
        }

        protected function keycap(x:int,y:int,w:int,h:int,brass:Boolean):Bitmap {
            var b:Bitmap=skin("key",x,y,w,h);
            if (!brass) {
                b.filters=[new ColorMatrixFilter([
                    0.09,0.12,0.04,0,-14,
                    0.12,0.29,0.12,0,-4,
                    0.16,0.25,0.18,0,-1,
                    0,0,0,1,0
                ])];
            }
            return b;
        }

        protected function idle(sprite:Bitmap,amount:Number=2):void {
            idleSprites.push({b:sprite,top:sprite.y,bottom:sprite.y+sprite.height,depth:amount});
        }

        protected function animateView(now:int):void {
            for(var i:int=motions.length-1;i>=0;i--) {
                var m:Object=motions[i];
                var t:Number=Math.min(1,Math.max(0,(now-m.start)/m.duration));
                m.update(t*t*(3-2*t));
                if(t==1) motions.splice(i,1);
            }
            for each(var pose:Object in idleSprites) {
                var rise:int=Math.round(pose.depth*(1+Math.sin(now/650+pose.b.x))/2);
                pose.b.y=pose.top-rise;
                pose.b.height=pose.bottom-pose.b.y;
            }
        }

        // All motion belongs to one render. A new action drops any unfinished tween.
        protected function tween(ms:int,update:Function,guard:int=0):void {
            var now:int=getTimer();
            inputAfter=Math.max(inputAfter,now+guard);
            motions.push({start:now,duration:ms,update:update});
            update(0);
        }

        protected function get busy():Boolean { return getTimer()<inputAfter; }

        // Fade the outgoing display list, without capturing or blending VHS frames.
        protected function dissolve(old:Sprite,ms:int,dip:Number=0):void {
            if(!old) return;
            old.mouseChildren=old.mouseEnabled=false;
            var veil:Shape=new Shape();
            if(dip>0) {
                veil.graphics.beginFill(0x051013);
                veil.graphics.drawRect(0,0,1280,720);
                veil.graphics.endFill();
            }
            addChildAt(old,getChildIndex(inputLayer));
            addChildAt(veil,getChildIndex(inputLayer));
            tween(ms,function(p:Number):void {
                old.alpha=1-p;
                veil.alpha=dip*Math.sin(Math.PI*p);
                if(p==1) {
                    removeChild(old);
                    removeChild(veil);
                }
            },int(ms*0.48));
        }

        protected function scene(id:String):void {
            photo("scene_"+id);
        }

        // Register at the centre of the visible bottom edge, ignoring transparent padding.
        protected function place(key:String,cx:Number,feet:Number,h:Number,shadow:Boolean=false):Bitmap {
            var data:BitmapData=bitmapDataFor(key);
            var bounds:Rectangle=data.getColorBoundsRect(0xFF000000,0,false);
            var ratio:Number=h/bounds.height;
            if (shadow) {
                var s:Shape=new Shape();
                var radius:Number=bounds.width*ratio*0.58;
                s.graphics.beginFill(0x130E0C,0.4);
                s.graphics.drawEllipse(cx-radius,feet-5,radius*2,11);
                layer.addChild(s);
            }
            return photo(key,cx-(bounds.x+bounds.width/2)*ratio,feet-bounds.bottom*ratio,data.width*ratio);
        }

        protected function bind(id:String,x:int,y:int,w:int,h:int,desc:String=""):Sprite {
            var area:Sprite=new Sprite();
            area.name=id;
            area.graphics.beginFill(0,0);
            area.graphics.drawRect(0,0,w,h);
            area.graphics.endFill();
            area.x=x;
            area.y=y;
            area.buttonMode=true;
            area.mouseChildren=false;
            inputLayer.addChild(area);
            targets[id]=area;
            area.addEventListener(MouseEvent.CLICK,function(e:MouseEvent):void {
                if (!busy && targets[id]===area) act(id);
            });
            area.addEventListener(MouseEvent.ROLL_OVER,function(e:MouseEvent):void {
                if (!desc && id!="look" && id!="face" && id!="shape" && w<520) {
                    area.graphics.beginFill(GOLD,0.10);
                    area.graphics.drawRect(0,0,w,h);
                    area.graphics.endFill();
                }
                if (tip && desc) tip.text=desc;
            });
            area.addEventListener(MouseEvent.ROLL_OUT,function(e:MouseEvent):void {
                area.graphics.clear();
                area.graphics.beginFill(0,0);
                area.graphics.drawRect(0,0,w,h);
                area.graphics.endFill();
                if (tip && targets[id]===area) tip.text="";
            });
            return area;
        }

        protected function button(id:String,title:String,x:int,y:int,w:int,primary:Boolean=false,h:int=46):void {
            var face:Bitmap=keycap(x,y,w,h,primary);
            var caption:TextField=label(title,x,y+(h-30)/2-2,w,17,primary?INK:PAPER,true,"center");
            var target:Sprite=bind(id,x,y,w,h);
            target.addEventListener(MouseEvent.MOUSE_DOWN,function(e:MouseEvent):void {
                face.y=y+2;
                caption.y+=2;
            });
            target.addEventListener(MouseEvent.ROLL_OUT,function(e:MouseEvent):void {
                face.y=y;
                caption.y=y+(h-30)/2-2;
            });
        }

        // Thin light follows the sprite alpha. Keep the original broad click targets.
        private function rim(item:DisplayObject,active:Boolean):void {
            var line:Boolean=item is Shape;
            if(line) item.alpha=active?0.92:0.33;
            item.filters=active ? [new GlowFilter(0xFFF3BC,0.98,4,4,3,2),
                                   new GlowFilter(0xFFB347,0.81,14,14,1.8,2)]
                                : [new GlowFilter(0xFFDE90,0.73,5,5,1.65,2)];
        }

        // In the painted backgrounds trace the lit jamb or handle, not the hit box.
        protected function edge(points:Array):Shape {
            var line:Shape=new Shape();
            line.graphics.lineStyle(2,0xFFDF9A,1,true);
            line.graphics.moveTo(points[0],points[1]);
            for(var i:int=2;i<points.length;i+=2) line.graphics.lineTo(points[i],points[i+1]);
            layer.addChild(line);
            return line;
        }

        protected function clearHighlights():void {
            for each(var item:DisplayObject in highlights) {
                item.filters=[];
                if(item is Shape) item.visible=false;
            }
            focused=null;
            highlights=[];
            if(tip) tip.text="";
        }

        protected function spot(id:String,desc:String,x:int,y:int,w:int,h:int,item:DisplayObject):void {
            highlights.push(item);
            rim(item,false);
            var area:Sprite=bind(id,x,y,w,h,desc);
            area.addEventListener(MouseEvent.ROLL_OVER,function(e:MouseEvent):void {
                if(targets[id]!==area) return;
                if(focused) rim(focused,false);
                focused=item;
                rim(item,true);
            });
            area.addEventListener(MouseEvent.ROLL_OUT,function(e:MouseEvent):void {
                if(focused!==item) return;
                focused=null;
                rim(item,false);
            });
        }

        protected function act(id:String):void {}
    }
}
