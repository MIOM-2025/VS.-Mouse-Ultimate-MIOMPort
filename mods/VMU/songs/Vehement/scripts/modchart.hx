import funkin.backend.shaders.WiggleEffect;
import openfl.filters.ShaderFilter;

if (!FlxG.save.data.modcharts) {
    disableScript();
    return;
}

var wiggleEffect:WiggleEffect;
var camSustains:HudCamera;

function create() {
    wiggleEffect = new WiggleEffect();
    wiggleEffect.waveFrequency = 9.42; 
    wiggleEffect.waveSpeed = 10;
    wiggleEffect.waveAmplitude = 0; 

    camSustains = new HudCamera();
    camSustains.bgColor = 0;
    camSustains.downscroll = Options.downscroll; 
    camSustains.setFilters([new ShaderFilter(wiggleEffect.shader)]);
    
    FlxG.cameras.add(camSustains, false);
    // Keep the judgement camera above every camera Vehement adds.
    // camCombo 由 songs/UI.hx 在 postCreate 里创建，create() 阶段它还是 null，
    // 直接引用未注册的变量会让 hscript 抛 Unknown variable，所以延后一拍再重排。
    new FlxTimer().start(0.1, function(_) {
        if (camCombo != null) { FlxG.cameras.remove(camCombo, false); FlxG.cameras.add(camCombo, false); }
    });
}

function onNoteCreation(event) {
    var note = event.note;
    if (note.strumLine == strumLines.members[0] && note.isSustainNote) {
        note.cameras = [camSustains];
    }
}

function stepHit(curStep:Int) {
    wiggleEffect.waveAmplitude = 0;

    if ((curStep >= 299 && curStep < 304) || (curStep >= 335 && curStep < 350) || (curStep >= 368 && curStep < 385)) {
        wiggleEffect.waveAmplitude = 0.005;
    }
}

function postUpdate(elapsed:Float) {
    camSustains.scroll.set(camHUD.scroll.x, camHUD.scroll.y);
    camSustains.zoom = camHUD.zoom;
    
    wiggleEffect.shader.uTime.value = [Conductor.songPosition / 1000];
}