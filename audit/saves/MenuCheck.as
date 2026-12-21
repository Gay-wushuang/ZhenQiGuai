package {
    import flash.display.*;
    import flash.geom.Point;
    import flash.events.*;
    import flash.utils.*;
    public class MenuCheck extends Investigation {
        private var route:Array;
        private var pulse:Timer;
        private var index:int=0;
        public function MenuCheck() {
            super();
            route="begin move KEY write1 WAIT WAIT esc takeTape KEY write1 WAIT WAIT confirm WAIT WAIT home confirm begin confirm move takeTape insert KEY write2 esc KEY load1 confirm KEY load2 confirm visit board finish drawer WAIT WAIT WAIT WAIT WAIT restart slots load1".split(" ");
            setTimeout(startTest,1400);
        }
        private function startTest():void {
            pulse=new Timer(530);
            pulse.addEventListener(TimerEvent.TIMER,step);
            pulse.start();
        }
        private function step(e:TimerEvent):void {
            if(index==route.length){trace("FINISH",getTimer());pulse.stop();return;}
            var id:String=route[index++];
            trace("ACTION",index,getTimer(),id);
            if(id=="WAIT")return;
            if(id=="TIMEOUT") {pulse.stop();setTimeout(pulse.start,46200);return;}
            if(id=="KEY"||id=="esc") {
                stage.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_DOWN,true,false,0,id=="KEY"?83:27));
                return;
            }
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
