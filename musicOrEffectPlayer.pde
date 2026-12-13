/*
usage:


Music bgm;
Music questionEffect;

void setup() {
  size(800, 600);

  bgm = new Music(this, "bgm.ogg", true);                 //music
  questionEffect = new Music(this, "question.ogg", false); //effect

  bgm.Loop();

}

// 第一個parameter 固定this
// 第二個parameter 寫路徑
// 第三個parameter 音樂:true,音效:false;

剩下功能有 Play() Loop() Pause() Stop()

*/

import processing.sound.*;

public static class Music {
  public final SoundFile sound;
  public final boolean isMusic;

  public static float musicVolume = 0.5f;
  public static float effectVolume = 0.5f;

  // to modify all music
  private static final ArrayList<Music> sounds = new ArrayList<Music>();

  public Music(PApplet app, String route, boolean isMusic) {
    // to get "this" in the main .pde
    this.sound = new SoundFile(app, route);
    this.isMusic = isMusic;
    sounds.add(this);
  }

  private float volume() {
    return isMusic ? musicVolume : effectVolume;
  }

  public static void MusicVolumeChange(float v) {
    float value = PApplet.constrain(v, 0, 1);
    if (value == musicVolume) return;

    musicVolume = value;
    for (Music audio : sounds) {
      if (audio.isMusic) audio.sound.amp(value);
    }
  }

  public static void EffectVolumeChange(float v) {
    float value = PApplet.constrain(v, 0, 1);
    if (value == effectVolume) return;

    effectVolume = value;
    for (Music audio : sounds) {
      if (!audio.isMusic) audio.sound.amp(value);
    }
  }

  public void Play() {
    if(volume() <= 0.001f) { return; }
    sound.play(1.0f, volume());
  }

  public void Loop() {
    sound.loop(1.0f, volume());
  }

  public void Pause() {
    sound.pause();
  }

  public void Stop() {
    sound.stop();
  }
}
