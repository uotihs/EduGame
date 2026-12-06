static { System.setProperty("sun.java2d.uiScale", "1.0"); }

SaveManager saver;
MapData mapData;
int[][] roomDisData;
MobData[][][] mobData;
ObstacleData[][][] obsData;

final int rows = 7, columns = 9;

float gridSize, transitionTimer = 0;
float baseWidth = 935, baseHeight = 765, winScale = 1.0, offsetX = 0, offsetY = 0;
TransDir transDir;
int currentRow = 2, currentColumn = 2, bossKilled = 0;

boolean isFirst = true, up = false, down = false, left = false,
  right = false, isShooting = false, isPaused = false;
boolean[] chestLooted = {false, false, false};

boolean[] obsArr;
ArrayList<Mob> mobArr;
ArrayList<Mob>[] mobGridArr;
ArrayList<Bullet> bulletArr = new ArrayList<Bullet>(),
  splitParentArr = new ArrayList<Bullet> ();

Player player;
Weapon weapon;
Mob legMob = null;
Boss boss = null;
CutScene cutScene;
QuizUI quiz;
StartPanel startPanel;
basicScenePauseUI bsPUI;
basicSceneUI bsUI;
Particles particleHandler;

PImage backgroundImage, playerImage, bossHealthBarFrame, miniMapImage;
PImage[] tiles = new PImage[16], bulletImages = new PImage[6], pauseButtonImages = new PImage[3],
  mobImages = new PImage[18], weaponImages = new PImage[4], text = new PImage[7];
PFont mandarinFont;

//dev testing mode
boolean devMode = false;
final int devR = 4, devC = 2;




public Music PlayerHurtSound;
public Music MonsterHurtSound;
public Music RewardSound;
public Music MonsterDieSound;
public Music GunShootSound;
public Music BackGroundMusic;





public void settings()
{
  fullScreen(P2D);
  noSmooth();
}

void setup()
{
  frameRate(30);
  ((PGraphicsOpenGL)g).textureSampling(2);


  PlayerHurtSound = new Music(this,"sounds/SFX_Player_Hurt.ogg",false);
  MonsterHurtSound = new Music(this,"sounds/SFX_Monster_Hurt.ogg",false);
  RewardSound = new Music(this,"sounds/SFX_Reward.ogg",false);
  MonsterDieSound = new Music(this,"sounds/SFX_Monster_Die.ogg",false);
  GunShootSound = new Music(this,"sounds/SFX_Gun_Shoot.ogg",false);
  BackGroundMusic = new Music(this,"sounds/BGM_Arcade_Study_Seamless_Loop.ogg",true);

  BackGroundMusic.Loop();  
  initializeGame();
}

void draw()
{
  fullScreenTweak();
  background(0);
  translate(offsetX, offsetY);
  scale(winScale);

  if(startPanel.nowPage != 1)
  {
    startPanel.draw();
    return;
  }
  
  pushMatrix();
  focus();
  
  renderBackground();
  renderDoors();
  renderObstacles();
  
  if(!isPaused && transitionTimer <= 0)
  {
    if(player.isDead()) { gameOver(); }
    player.move();
    player.shoot();
    player.updateReloadTimer();
    player.updateHitTimer();
    weapon.updateWeapon();
  
    mobsMove();
    clearDeadMobs();
  
    bulletsMove();
    clearHitBullets();
    addSplitBullets();
  }
  renderBullets();
  renderMobs();
  player.renderPlayer();
  weapon.renderWeapon();
  showHint();
  renderBossHealthBar();
  if(!isPaused && transitionTimer <= 0) { particleHandler.move(); }
  
  popMatrix();
  
  if(isPaused && cutScene.cutSceneType == null) { renderMask(); }
  if(quiz.current == null) { bsUI.printUI(); }
  if(transitionTimer > 0)
  {
    updateTransition();
    renderRoomTransition();
  }
  if(transitionTimer <= 0 || bossKilled == 3)
  {
    cutScene.renderCutScene();
    cutScene.updateCutSceneTimer();
  }
  quiz.display(#2A8100);
  renderBlackBars();
}

void keyPressed() { updateDirection(true); }
void keyReleased() { updateDirection(false); }
void mousePressed() { if(!isPaused) { isShooting = true; } }
