package {
    import flash.display.*;
    import flash.geom.Point;
    import flash.events.*;
    import flash.utils.*;
    public class InputReview extends Investigation {
        private var route:Array;
        private var pulse:Timer;
        private var index:int=0;
        public function InputReview() {
            super();
            route="hover down out help k27 begin move takeTape insert k32 k39 k37 help k39 k27 k39".split(" ");
            setTimeout(startTest,900);
        }
        private function startTest():void {
            pulse=new Timer(340);
            pulse.addEventListener(TimerEvent.TIMER,step);
            pulse.start();
        }
        private function step(e:TimerEvent):void {
            if(index==route.length){trace("FINISH",getTimer());pulse.stop();return;}
            var id:String=route[index++];
            trace("ACTION",index,getTimer(),id);
            if(id.charAt(0)=="k") {
                stage.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_DOWN,true,false,0,uint(id.substr(1))));
                return;
            }
            if(id=="hover"||id=="down"||id=="out") {
                var nameOfEvent:String=id=="hover"?MouseEvent.ROLL_OVER:(id=="down"?MouseEvent.MOUSE_DOWN:MouseEvent.ROLL_OUT);
                targets.begin.dispatchEvent(new MouseEvent(nameOfEvent));
                trace("BUTTON", id, targets.begin.graphics, layer.getChildAt(layer.numChildren-5).y);
                return;
            }
            if(id=="TIMEOUT") {pulse.stop();setTimeout(pulse.start,46200);return;}
            var obj:Sprite=targets[id] as Sprite;
            if(!obj) {trace("ERROR missing",id);pulse.stop();return;}
            var p:Point=obj.localToGlobal(new Point(obj.width/2,obj.height/2));
            var stack:Array=stage.getObjectsUnderPoint(p);
            var top:DisplayObject=stack.pop();
            while(top && !(top is Sprite)) top=top.parent;
            if(top!=obj) {trace("ERROR occluded",id,top);pulse.stop();return;}
            obj.dispatchEvent(new MouseEvent(MouseEvent.CLICK,true,false,obj.width/2,obj.height/2));
        }
    }
}
