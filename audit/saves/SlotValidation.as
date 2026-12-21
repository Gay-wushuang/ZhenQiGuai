package {
    import flash.display.*;
    import flash.net.SharedObject;
    import flash.geom.Point;
    import flash.events.*;
    import flash.utils.*;
    public class SlotValidation extends Investigation {
        private var route:Array;
        private var pulse:Timer;
        private var index:int=0;
        public function SlotValidation() {
            super();
            // Use a fresh QA movie only. Never write fixtures into the release store.
            if(loaderInfo.url.indexOf("/SlotValidation.swf")<0) return;
            var temp:SharedObject=SharedObject.getLocal("ZhenQiGuai_NightShift");
            if(temp.size!=0) {trace("NONEMPTY");return;}
            temp.data.slot1="bad json";
            temp.data.slot2='{"version":999}';
            route="begin move takeTape slots verify write3 WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT WAIT write1 confirm load1 confirm".split(" ");
            setTimeout(startTest,900);
        }
        private function startTest():void {
            pulse=new Timer(475);
            pulse.addEventListener(TimerEvent.TIMER,step);
            pulse.start();
        }
        private function step(e:TimerEvent):void {
            if(index==route.length){trace("FINISH",getTimer());pulse.stop();return;}
            var id:String=route[index++];
            trace("ACTION",index,getTimer(),id);
            if(id=="WAIT")return;
            if(id=="TIMEOUT") {pulse.stop();setTimeout(pulse.start,46200);return;}
            if(id=="verify") {
                if(!targets.load0 || targets.load1 || targets.load2 || targets.load3) {trace("ERROR invalid load offered");pulse.stop();}
                else trace("OK invalid and empty slots unavailable");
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
