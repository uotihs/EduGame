import java.util.Arrays;
import java.util.ArrayList;
import java.util.Comparator;

private final int[] U = {-1, 0}, D = {1, 0}, L = {0, -1}, R = {0, 1};

public final int[][][] directions =
  {{U, D, L, R}, {U, D, R, L}, {U, L, D, R}, {U, L, R, D}, {U, R, D, L}, {U, R, L, D},
  {D, U, L, R}, {D, U, R, L}, {D, L, U, R}, {D, L, R, U}, {D, R, U, L}, {D, R, L, U},
  {L, U, D, R}, {L, U, R, D}, {L, D, U, R}, {L, D, R, U}, {L, R, U, D}, {L, R, D, U},
  {R, U, D, L}, {R, U, L, D}, {R, D, U, L}, {R, D, L, U}, {R, L, U, D}, {R, L, D, U}};

public enum TargetType {PLAYER, MOBS}
public enum TransDir {TUP, TDOWN, TLEFT, TRIGHT}
public enum HitResult {NOT_HIT, HIT_OBS, HIT_TARGET}
public enum CutSceneType {FINAL_DOOR_DISPLAY, BOSS_INTRO, GAME_INTRO, GAME_OVER, WIN,
  Q_CORRECT, Q_WRONG}
public enum ParticleType {BULLET_TRACE, BULLET_SPARK, HEALING, BLEED,
  MOB_SUMMON, MOB_DIE}

public static <T> T[] appendTo(T[] oldArr, T item)
{
  //never call this helper func dynamically.
  T[] newArr = Arrays.copyOf(oldArr, oldArr.length + 1);
  newArr[newArr.length-1] = item;
  return newArr;
}

public void fullScreenTweak()
{
  if(isFirst)
  {
    winScale = min((float)width / baseWidth, (float)height / baseHeight);
    offsetX = (width - baseWidth * winScale) / 2.0;
    offsetY = (height - baseHeight * winScale) / 2.0;
    width = (int)baseWidth;
    height = (int)baseHeight;
    isFirst = false;
  }
}

@Override
// do not touch this function.
protected void handleMouseEvent(processing.event.MouseEvent event)
{
  int scaledX = int((event.getX() - offsetX) / winScale),
    scaledY = int((event.getY() - offsetY) / winScale);
  processing.event.MouseEvent scaledEvent = new processing.event.MouseEvent(
    event.getNative(), event.getMillis(), event.getAction(), event.getModifiers(),
    scaledX, scaledY, event.getButton(), event.getCount());
  super.handleMouseEvent(scaledEvent);
}

public void initializeGame()
{
  int realW = width, realH = height;
  width = (int)baseWidth; height = (int)baseHeight;
  saver = new SaveManager();
  initializeImages();
  initializeSounds();
  gridSize = width / 11;
  particleHandler = new Particles();
  startPanel = new StartPanel(width,height);
  bsPUI = new basicScenePauseUI(width,height);
  bsUI = new basicSceneUI(width,height,bsPUI);
  BackGroundMusic.Loop(); 
  if(devMode)
  {
    Music.MusicVolumeChange(0);
    Music.EffectVolumeChange(0);
  }
  width = realW; height = realH;
}

public void startNewGame()
{
  mapData = saver.loadFromData();
  roomDisData = mapData.roomDistData;
  mobData = mapData.mobData;
  obsData = mapData.obsData;
  tmpPrintRoomDisData();
  
  currentRow = 2;
  currentColumn = 2;
  if(devMode) { currentRow = devR; currentColumn = devC; }
  bossKilled = 0;
  transitionTimer = 0;
  legMob = null;
  boss = null;
  isPaused = false;
  chestLooted = new boolean[] {false, false, false};
  updateAllArrays();
  
  player = new Player();
  weapon = new Weapon();
  cutScene = new CutScene();
  particleHandler.clearParticles();
  quiz = new QuizUI();
  if(devMode) { return; }
  cutScene.setCutSceneType(CutSceneType.GAME_INTRO);
  cutScene.setCutSceneTimer(80);
}

public void updateDirection(boolean inputValue)
{
  if(startPanel.nowPage != 1) { return; }
  if((keyCode == 87) || (keyCode == 38)) { up = inputValue; }
  if((keyCode == 83) || (keyCode == 40)) { down = inputValue; } 
  if((keyCode == 65) || (keyCode == 37)) { left = inputValue; }
  if((keyCode == 68) || (keyCode == 39)) { right = inputValue; }
  if(keyCode == 82 && !isPaused) { player.reload(); }
  if(keyCode == 32 && inputValue) { cutScene.skipOrContinue(); }
  int thisRoomValue = roomDisData[currentRow][currentColumn];
  boolean hasEmptyChest = thisRoomValue % 10 == 2 &&
    !chestLooted[thisRoomValue / 10 - 1];
  if(keyCode == 67 && hasEmptyChest)
  {
    float dChest = dist(player.getPlayerX() + player.getPlayerSize() / 2,
       player.getPlayerY() + player.getPlayerSize() / 2,
       width / 2, height / 2);
     if(dChest > gridSize * 2.5) { return; }
    openChest();
  }
  if(keyCode == 69 && inputValue && transitionTimer <= 0 &&
    !player.isDead() && quiz.current == null)
  {
    isPaused = !isPaused;
    ButtonSound.Play();
  }
}

public void renderCursor()
{
  pushMatrix();
  pushStyle();
  translate(mouseX, mouseY);
  noStroke();
  fill(#FFFFFF);
  float cursorSize = 30 + sqrt(clickTimer * 2);
  imageMode(CENTER);
  image(cursorImage, 0, 0, cursorSize, cursorSize);
  popStyle();
  popMatrix();
}

public void openChest()
{
  int thisRoomValue = roomDisData[currentRow][currentColumn];
  int roomType = thisRoomValue / 10;
  chestLooted[thisRoomValue / 10 - 1] = true;
  isPaused = true;
  GroundSlamSound.Play();
  switch(roomType)
  {
    case 1:
      quiz.askForPhysic((int choice) -> quiz.handleQuizResult(roomType, choice, 2));
      break;
    case 2:
      quiz.askForMath((int choice) -> quiz.handleQuizResult(roomType, choice, 3));
      break;
    case 3:
      quiz.askForChemistry((int choice) -> quiz.handleQuizResult(roomType, choice, 1));
      break;
  }
}

public void showHint()
{
  int thisRoomValue = roomDisData[currentRow][currentColumn];
  boolean hasEmptyChest = thisRoomValue % 10 == 2 &&
    !chestLooted[thisRoomValue / 10 - 1];
  if(currentRow == 2 && currentColumn == 2)
   {
     float dTop = dist(player.getPlayerX() + player.getPlayerSize() / 2,
       player.getPlayerY() + player.getPlayerSize() / 2,
       width / 2, gridSize * 1.5);
     if(!(bossKilled < 3 && dTop < gridSize * 1.5)) { return; }
     float alpha = map(dTop, gridSize * 1.5, gridSize * 0.2, 0, 255);
     tint(#FFFFFF, alpha);
     image(text[4 + bossKilled], width / 2.16, gridSize / 2,
       (bossKilled == 1)? 60 : 68, 28);
     noTint();
   }
   else if(hasEmptyChest)
   {
     float dChest = dist(player.getPlayerX() + player.getPlayerSize() / 2,
       player.getPlayerY() + player.getPlayerSize() / 2,
       width / 2, height / 2);
     if(dChest > gridSize * 2.5) { return; }
     float alpha = map(dChest, gridSize * 2.5, gridSize, 0, 255);
     tint(#FFFFFF, alpha);
     //33 * 9
     image(text[3], gridSize * 4.7, gridSize * 3.7, 132, 36);
     noTint();
   }
}

public void focus()
{
  float zoom = 1.0, focusX = width / 2.0, focusY = height / 2.0;
  if (transitionTimer > 0)
  {
    float t, z;
    if(transitionTimer > 30) { t = map(transitionTimer, 60, 30, 0, 1); }
    else { t = map(transitionTimer, 30, 0, 1, 0); }
    if(t < 0.5) { z = 4 * pow(t, 3);}
    else { z = 1 - pow(-2 * t + 2, 3) / 2.0; }
    zoom = 1.0 + 0.8 * z;
    focusX = player.getPlayerX() + player.getPlayerSize() / 2;
    focusY = player.getPlayerY() + player.getPlayerSize() / 2;
  }
  translate(focusX, focusY);
  scale(zoom);
  translate(-focusX, -focusY);
}

public void shake()
{
  if(!isShakeEnable) { return; }
  if(shakeTimer > 0)
  {
    float delta = sqrt(shakeTimer);
    translate(random(-delta, delta), random(-delta, delta));
  }
}

public void renderLowHealthEffect()
{
  fill(#F21839, 30);
  rect(0, 0, width, height);
  if(frameCount % 30 == 0)
  {
    fill(#A21228, 30);
    rect(0, 0, width, height);
    shakeTimer = 4;
    particleHandler.addBleed(player.getPlayerX() + player.getPlayerSize() / 2,
      player.getPlayerY() + player.getPlayerSize() / 2);
    TypewritterSound.Play();
  }
}

public void renderPauseMask()
{
  fill(227, 189, 85, 70);
  rect(0, 0, width, height);
}

public void renderRoomTransition()
{
  float startAngle = 0, centerX = player.getPlayerX() + player.getPlayerSize() / 2,
    centerY = player.getPlayerY() + player.getPlayerSize() / 2;
    
  if(transDir == TransDir.TUP) { startAngle = PI * 1.5; }
  else if (transDir == TransDir.TRIGHT) { startAngle = 0; }
  else if (transDir == TransDir.TDOWN) { startAngle = HALF_PI; }
  else if (transDir == TransDir.TLEFT) { startAngle = PI; }

  float progress = 0, eased = 0;
  if(transitionTimer > 30) { progress = map(transitionTimer, 60, 30, 0, 1); }
  else { progress = map(transitionTimer, 30, 0, 0, 1); }
  if(progress < 0.5) { eased = 4 * pow(progress, 3); }
  else { eased = 1 - pow(-2 * progress + 2, 3) / 2.0; }
  
  noStroke();
  fill(#061D43);
  
  if(transitionTimer > 30)
  {
    donutShape(centerX, centerY, startAngle, startAngle + TWO_PI * eased,
      gridSize * 1.5, width * winScale);
    circle(centerX, centerY, gridSize * 3 * eased + 2);
  }
  else
  {
    donutShape(centerX, centerY, startAngle + TWO_PI * eased, startAngle + TWO_PI,
      gridSize * 1.5, width);
    circle(centerX, centerY, gridSize * 3 * (1 - eased) + 2);
  }
}

public void renderBlackBars()
{
  noStroke();
  fill(0);
  float barWidth = offsetX / winScale;
  float barHeight = offsetY / winScale;
  rect(-barWidth, -barHeight, barWidth, height + barHeight * 2); //left
  rect(width, -barHeight, barWidth, height + barHeight * 2); //right
  rect(0, -barHeight, width, barHeight); //top
  rect(0, height, width, barHeight); //bottom 
}

public void donutShape(float centerX, float centerY,
  float startAngle, float endAngle, float innerR, float outerR)
{
  int steps = 60;
  float dAngle = (endAngle - startAngle) / steps;
  beginShape();
  for(int i = 0; i <= steps; i++)
  {
    float curAngle = startAngle + i * dAngle;
    vertex(centerX + cos(curAngle) * innerR, centerY + sin(curAngle) * innerR);
  }
  for(int i = steps; i >= 0; i--)
  {
    float curAngle = startAngle + i * dAngle;
    vertex(centerX + cos(curAngle) * outerR, centerY + sin(curAngle) * outerR); 
  }
  endShape(CLOSE);
}

public void starShape(float centerX, float centerY, float starSize)
{
  beginShape();
  int steps = 12;
  int[][] points = new int[][] {{1, 1}, {-1, 1}, {-1, -1}, {1, -1}};
  for(int i = 0; i < 4; i++)
  {
    for(int j = 0; j <= steps; j++)
    {
      float thisAngle = PI * (1 + i / 2.0 + 1.0 / steps / 2 * j);
      vertex(centerX + starSize * (points[i][0] + cos(thisAngle)),
        centerY + starSize * (points[i][1] + sin(thisAngle)));
    }
  }
  endShape(CLOSE);
}

public void gameOver()
{
  isPaused = true;
  PlayerDieSound.Play();
  cutScene.setCutSceneType(CutSceneType.GAME_OVER);
  cutScene.setCutSceneTimer(60);
}

public void wonGame()
{
  isPaused = true;
  RewardSound.Play();
  cutScene.setCutSceneType(CutSceneType.WIN);
  transitionTimer = 0;
}

public void updateObsArr()
{
  // rows * columns
  // remember this bool arr has conflict with old storing method.
  obsArr = new boolean[rows * columns];
  for(ObstacleData obs : obsData[currentRow][currentColumn])
  {
    obsArr[(obs.getObsRow() - 1) * columns + obs.getObsColumn() - 1] = true;
  }
}

public boolean isObstacle(int thisRow, int thisColumn)
{
  //Subtract 1 to solve the conflict.
  thisRow -= 1;
  thisColumn -= 1;
  if(thisRow < 0 || thisRow > rows - 1 ||
    thisColumn < 0 || thisColumn > columns - 1) { return true; }
  else { return obsArr[thisRow * columns + thisColumn]; }
}

public void updateMobsGridArray()
{
  mobGridArr = new ArrayList[rows * columns];
  for(int i = 0; i < mobGridArr.length; i++) { mobGridArr[i] = new ArrayList<Mob>(); }
  for(Mob mob: mobArr)
  {
    int mobRow = max((int)((mob.getMobY() + gridSize / 2) / gridSize) - 1, 0),
       mobColumn = max((int)((mob.getMobX() + gridSize / 2) / gridSize) - 1, 0);
    mobGridArr[mobRow * columns + mobColumn].add(mob);
  }
}

public void updateMobsArray()
{
  mobArr = new ArrayList<Mob> ();
  MobData[] thisMobsData = mobData[currentRow][currentColumn];
  if(thisMobsData != null)
  {
    int roomValue = roomDisData[currentRow][currentColumn];
    if(roomValue % 10 == 3)
    {
      legMob = new Mob(thisMobsData[0]);
      particleHandler.addMobSummon(legMob.getMobX() + legMob.getMobSize() / 2,
        legMob.getMobY() + legMob.getMobSize() / 2);
      boss = new Boss();
      cutScene.setCutSceneType(CutSceneType.BOSS_INTRO);
      return;
    }
    for(MobData thisMobData: thisMobsData)
    {
      if(thisMobData.getMobHealth() > 0)
      {
        Mob newMob = new Mob(thisMobData);
        mobArr.add(newMob);
        particleHandler.addMobSummon(newMob.getMobX() + newMob.getMobSize() / 2,
          newMob.getMobY() + newMob.getMobSize() / 2);
      }
    }
  }
}

public void clearDeadMobs()
{
  if(mobArr.size() != 0)
  {
    mobArr.removeIf(mob -> 
    {
      if(mob.isDead())
      {
        int curMobRow = max((int)((mob.getMobY() + gridSize / 2) / gridSize) - 1, 0),
          curMobColumn = max((int)((mob.getMobX() + gridSize / 2) / gridSize) - 1, 0);
        mobGridArr[curMobRow * columns + curMobColumn].remove(mob);
        particleHandler.addMobDie(mob.getMobX() + mob.getMobSize(),
          mob.getMobY() + mob.getMobSize());
        return true;
      }
      return false;
    });
    if(mobArr.size() == 0 && legMob == null) { roomCleared(); }
  }
  if(legMob != null)
  {
    if(legMob.isDead())
    {
      legMob = null;
      boss = null;
      mobArr = new ArrayList<Mob> ();
      mobGridArr = new ArrayList[rows * columns];
      for(int i = 0; i < mobGridArr.length; i++) { mobGridArr[i] = new ArrayList<Mob>(); }
      bossRoomCleared();
    }
  }
}

public void roomCleared()
{
  mobData[currentRow][currentColumn] = null;
  bulletArr.clear();
  player.addPlayerHealth(20);
  RewardSound.Play();
  println("Normal clear");
}

public void bossRoomCleared()
{
  mobData[currentRow][currentColumn] = null;
  bulletArr.clear();
  player.addPlayerHealth(50);
  bossKilled += 1;
  weapon.upgradeWeapon();
  FinalDoorSound.Play();
  cutScene.setCutSceneType(CutSceneType.FINAL_DOOR_DISPLAY);
  println("Boss clear: "+bossKilled);
}

public void mobsMove()
{
  for(Mob thisMob: mobArr)
  {
    thisMob.move();
    if(!thisMob.isInSameGrid())
    {
      int preMobRow = thisMob.getPreRow(),
        preMobColumn = thisMob.getPreColumn(),
        curMobRow = max((int)((thisMob.getMobY() + gridSize / 2) / gridSize) - 1, 0),
        curMobColumn = max((int)((thisMob.getMobX() + gridSize / 2) / gridSize) - 1, 0);
      mobGridArr[preMobRow * columns + preMobColumn].remove(thisMob);
      mobGridArr[curMobRow * columns + curMobColumn].add(thisMob);
      thisMob.updateRC();
    }
    thisMob.updateHitTimer();
    thisMob.updateStageTimer();
    thisMob.addAttackCooldown(-1);
  }
  if(legMob != null)
  {
    legMob.move();
    legMob.updateHitTimer();
    
    boss.teleportToLegMob();
    boss.updateStageTimer();
    boss.addAttackCooldown(-1);
    boss.attack();
  }
}

public void renderMobs()
{
  if(boss != null) { boss.renderBoss(); }
  for(int i = mobArr.size() - 1; i >= 0; i--)
  {
    mobArr.get(i).renderMob();
  }
}

public void renderBossHealthBar()
{
  if(boss != null) { boss.renderBossHealthBar(); }
}

public void updateBulletsArray()
{
  bulletArr.clear(); 
}

public void clearHitBullets()
{
  bulletArr.removeIf(bullet -> 
    {
      if(bullet.hasHitObject())
      {
        if(bullet.bulletType == 2 && bullet.getHasHit() == HitResult.HIT_OBS)
        {
          splitParentArr.add(bullet);
        }
        particleHandler.addBulletSpark(
          bullet.getBulletX() + bullet.getBulletSize() / 2,
          bullet.getBulletY() + bullet.getBulletSize() / 2,
          bullet.getBulletStepX(), bullet.getBulletStepY());
        return true;
      }
      return false;
    });
}

public void addSplitBullets()
{
  for(Bullet bullet : splitParentArr)
  {
    float bX = bullet.getBulletX(), bY = bullet.getBulletY(),
      thisAngle = bullet.getBulletAngle(), spreadAngle = 0.5;
    bX -= cos(thisAngle) * 17; bY -= sin(thisAngle) * 17;
    for(int i = 0; i < 4; i++)
    {
      bulletArr.add(new Bullet(
        bX, bY, bX - cos(thisAngle + (i - 1.5) * spreadAngle),
        bY - sin(thisAngle + (i - 1.5) * spreadAngle), 10, 1, bullet.getTargetType()));
    }
  }
  splitParentArr.clear();
}

public void bulletsMove()
{
  for(Bullet thisBullet: bulletArr)
  {
    thisBullet.move();
    thisBullet.updateShiningStage();
  }
}

public void renderBullets()
{
   for(Bullet thisBullet: bulletArr)
   {
     thisBullet.renderBullet(); 
   }
}
  
public void initializeImages()
{
  mandarinFont = createFont("font/BoutiqueBitmap9x9_1.93.ttf", 48, false); 
  backgroundImage = loadImage("images/background.png");
  bossHealthBarFrame = loadImage("images/bossHealthBarFrame.png");
  miniMapImage = loadImage("images/minimap.png");
  cursorImage = loadImage("images/cursor.png");
  int tileSize = 128;
  PImage spritesheet = loadImage("images/spritesheet.png");
  PImage players = loadImage("images/playerImages.png");
  PImage weapons = loadImage("images/weaponImages.png");
  PImage bullets = loadImage("images/bullets.png");
  PImage mobs = loadImage("images/mobs.png");
  PImage words = loadImage("images/wordCards.png");
  PImage hints = loadImage("images/hintText.png");
  PImage pause = loadImage("images/pauseButton.png");
  for(int i=0; i < tiles.length; i++)
  {
    tiles[i] = spritesheet.get(tileSize * i, 0, tileSize, tileSize);
  }
  for(int i=0; i < playerImages.length; i++)
  {
    playerImages[i] = players.get(tileSize * i, 0, tileSize, tileSize);
  }
  for(int i = 0; i < bulletImages.length; i++)
  {
    bulletImages[i] = bullets.get(tileSize * i, 0, tileSize, tileSize); 
  }
  for(int i=0; i < mobImages.length; i++)
  {
    mobImages[i] = mobs.get(tileSize * i, 0, tileSize, tileSize);
  }
  for(int i=0; i < weaponImages.length; i++)
  {
    weaponImages[i] = weapons.get(tileSize * i, 0, tileSize, tileSize);
  }
  
  for(int i = 0; i < 3; i++)
  {
    text[i] = words.get(0, tileSize * i, tileSize * 3, tileSize); 
  }
  //66 * 18 -> 264 * 72
  text[3] = hints.get(0, 0, 264, 72);
  text[4] = hints.get(0, 72, 136, 56);
  text[5] = hints.get(136, 72, 120, 56);
  text[6] = hints.get(256, 72, 136, 56);
  
  for(int i = 0; i < pauseButtonImages.length; i++)
  {
    pauseButtonImages[i] = pause.get(tileSize * i, 0, tileSize, tileSize); 
  }
}

public void initializeSounds()
{
  PlayerHurtSound = new Music(this,"sounds/SFX_Player_Hurt.ogg",false);
  MonsterHurtSound = new Music(this,"sounds/SFX_Monster_Hurt.ogg",false);
  RewardSound = new Music(this,"sounds/SFX_Reward.ogg",false);
  WrongSound = new Music(this, "sounds/SFX_Wrong.wav", false);
  ButtonSound = new Music(this, "sounds/SFX_ButtonClicked.wav", false);
  TypewritterSound = new Music(this, "sounds/SFX_Typewritter.wav", false);
  PlayerDieSound = new Music(this,"sounds/SFX_Player_Die.ogg",false);
  PlayerFootstepSound = new Music(this, "sounds/SFX_Player_Footstep.wav", false);
  MobDieSound = new Music(this, "sounds/SFX_Mob_Die.wav", false);
  MobSummonSound = new Music(this, "sounds/SFX_Mob_Summon.wav", false);
  MobAttackSound = new Music(this, "sounds/SFX_Mob_Attack.wav", false);
  GunShootSound = new Music(this,"sounds/SFX_Gun_Shoot.ogg",false);
  GroundSlamSound = new Music(this, "sounds/SFX_Ground_Slam.wav", false);
  FinalDoorSound = new Music(this, "sounds/SFX_Stone_Secret_Door_Activate.ogg", false);
  QuestionShowSound = new Music(this, "sounds/SFX_Question_Show.wav", false);
  HealingSound = new Music(this, "sounds/SFX_Healing.wav", false);
  BackGroundMusic = new Music(this,"sounds/BGM_Arcade_Study_Seamless_Loop.ogg",true);
}

public void tmpPrintRoomDisData()
{
  for(int i=0; i < roomDisData.length; i++)
  {
    for(int j=0; j < roomDisData[i].length; j++)
    {
      System.out.print(roomDisData[i][j]+" ");
    }
    System.out.print("\n");
  }
}

public void tmpDisplayRoomInformation()
{
  fill(#FFFFFF);
  textSize(35);
  text("Current Row: "+currentRow+"; Current Column: "+currentColumn
      +"; RoomValue: "+roomDisData[currentRow][currentColumn], 35, 100);
  textSize(20);
  if(mobData[currentRow][currentColumn] != null)
  {
    for(int i=0; i < mobData[currentRow][currentColumn].length; i++)
    {
      MobData thisMob = mobData[currentRow][currentColumn][i];
      text(i +
          ": Row: "+ thisMob.getMobRow() +
          ", Column: "+ thisMob.getMobColumn() +
          ", Health: "+ thisMob.getMobHealth(), 60, 150+i*25);
    }
  }
  for(int i=0; i < obsData[currentRow][currentColumn].length; i++)
  {
    ObstacleData thisObs = obsData[currentRow][currentColumn][i];
    text(i +
        ": Row: "+ thisObs.getObsRow() +
        ", Column: "+ thisObs.getObsColumn() +
        ", Type: "+ thisObs.getObsType(), 430, 150+i*25); 
  }
}

public boolean hasTopRoom()
{
  //special final room door lock
  if(currentRow == 2 && currentColumn == 2 && bossKilled < 3) { return false; }
  if(currentRow - 1 < 0) { return false; }
  else if(roomDisData[currentRow - 1][currentColumn] == -1
    || (roomDisData[currentRow - 1][currentColumn] == 67 
    && roomDisData[currentRow][currentColumn] % 10 != 3)) { return false; }
  return true;
}

public boolean hasBottomRoom()
{
  if(currentRow + 1 > 4) { return false; }
  else if(roomDisData[currentRow + 1][currentColumn] == -1
    || (roomDisData[currentRow + 1][currentColumn] == 67 
    && roomDisData[currentRow][currentColumn] % 10 != 3)) { return false; }
  return true;
}

public boolean hasLeftRoom()
{
  if(currentColumn - 1 < 0) { return false; }
  else if(roomDisData[currentRow][currentColumn - 1] == -1
    || (roomDisData[currentRow][currentColumn - 1] == 67 
    && roomDisData[currentRow][currentColumn] % 10 != 3)) { return false; }
  return true;
}

public boolean hasRightRoom()
{
  if(currentColumn + 1 > 4) { return false; }
  else if(roomDisData[currentRow][currentColumn + 1] == -1
    || (roomDisData[currentRow][currentColumn + 1] == 67 
    && roomDisData[currentRow][currentColumn] % 10 != 3)) { return false; }
  return true;
}

public void renderBackground()
{
  image(backgroundImage, 0, 0, width, height);
}

public void renderDoors()
{
  if(mobArr.isEmpty() && legMob == null)
  {
    if(hasTopRoom()) {image(tiles[1], gridSize * 5, 0, gridSize, gridSize); }
    if(hasBottomRoom()) { image(tiles[3], gridSize * 5, height - gridSize, gridSize, gridSize); }
    if(hasLeftRoom()) { image(tiles[5], 0, gridSize * 4, gridSize, gridSize); }
    if(hasRightRoom()) { image(tiles[7], width - gridSize, gridSize * 4, gridSize, gridSize); } 
  }
  else
  {
    if(hasTopRoom()) {image(tiles[0], gridSize * 5, 0, gridSize, gridSize); }
    if(hasBottomRoom()) { image(tiles[2], gridSize * 5, height - gridSize, gridSize, gridSize); }
    if(hasLeftRoom()) { image(tiles[4], 0, gridSize * 4, gridSize, gridSize); }
    if(hasRightRoom()) { image(tiles[6], width - gridSize, gridSize * 4, gridSize, gridSize); }
  }
  //special final room door
  if(currentRow == 2 && currentColumn == 2)
  {
    image(tiles[bossKilled + 12], gridSize * 5, 0, gridSize, gridSize);
  }
  if(roomDisData[currentRow][currentColumn] % 10 == 3 && mobArr.isEmpty() && legMob == null)
  {
    float portalX = 0, portalY = 0;
    switch(roomDisData[currentRow][currentColumn] / 10)
    {
      case 1:
        portalX = width / 2;
        portalY = gridSize / 2;
        break;
      case 2:
        portalX = width - gridSize / 2;
        portalY = height / 2;
        break;
      case 3:
        portalX = width / 2;
        portalY = height - gridSize / 2;
        break;
    }
    pushMatrix();
    pushStyle();
    translate(portalX, portalY);
    rotate(frameCount % 32 / 8 * (PI / 2));
    imageMode(CENTER);
    float portalSize = gridSize + 2 + sqrt(abs(30 - frameCount % 60));
    image(tiles[16], 0, 0, portalSize, portalSize);
    popStyle();
    popMatrix();
  }
}

public void renderObstacles()
{
  ObstacleData[] thisObsArray = obsData[currentRow][currentColumn];
  
  for(int i=0; i < thisObsArray.length; i++)
  {
    float thisX = thisObsArray[i].getObsColumn() * gridSize;
    float thisY = thisObsArray[i].getObsRow() * gridSize;
    int thisType = thisObsArray[i].getObsType() + 8;
    image(tiles[thisType], thisX, thisY, gridSize, gridSize);
  }
}

public boolean isTeleportRoom() { return roomDisData[currentRow][currentColumn] == 67; }

public void teleportToSpawn()
{
  currentRow = 2;
  currentColumn = 2;
  updateAllArrays();
}

public void startRoomTransition(TransDir dir)
{
  if(transitionTimer > 0) return;
  transitionTimer = 60;
  transDir = dir;
}

public void updateTransition()
{
  if(transitionTimer <= 0) return;
  transitionTimer -= 1;
  if(transitionTimer == 30)
  {
    float playerSize = player.getPlayerSize();
    player.setPlayerX((width - playerSize) / 2);
    player.setPlayerY((height - playerSize) / 2);
    player.setFacing(0);
    if(transDir == TransDir.TUP)
    {
      enterTopPortal();
      player.setPlayerY(height - gridSize - playerSize);
    }
    else if(transDir == TransDir.TDOWN)
    {
      enterBottomPortal();
      player.setPlayerY(gridSize);
    }
    else if(transDir == TransDir.TLEFT)
    {
      enterLeftPortal();
      player.setPlayerX(width - gridSize - playerSize);
    }
    else if(transDir == TransDir.TRIGHT)
    {
      enterRightPortal();
      player.setPlayerX(gridSize);
    }
    if(isTeleportRoom())
    {
      teleportToSpawn();
      player.setPlayerX((width - playerSize) / 2);
      player.setPlayerY((height - playerSize) / 2);
    }
    if(roomDisData[currentRow][currentColumn] == 41) { wonGame(); }
    weapon.updateWeapon();
  }
}

public void enterTopPortal()
{
  if(hasTopRoom())
  { 
    currentRow -= 1;
    updateAllArrays();
  }
}
public void enterBottomPortal()
{
  if(hasBottomRoom())
  { 
    currentRow += 1;
    updateAllArrays();
  }
}
public void enterLeftPortal()
{
  if(hasLeftRoom())
  {
    currentColumn -= 1;
    updateAllArrays();
  }
}
public void enterRightPortal()
{
  if(hasRightRoom())
  { 
    currentColumn += 1;
    updateAllArrays();
  }
}

public void updateAllArrays()
{
  updateObsArr();
  updateMobsArray();
  updateMobsGridArray();
  updateBulletsArray();
  particleHandler.clearParticles();
}
