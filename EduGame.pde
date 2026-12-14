static { System.setProperty("sun.java2d.uiScale", "1.0"); }

SaveManager saver;
MapData mapData;
int[][] roomDisData;
MobData[][][] mobData;
ObstacleData[][][] obsData;

final int rows = 7, columns = 9;

float gridSize;
float baseWidth = 935, baseHeight = 765, winScale = 1.0, offsetX = 0, offsetY = 0;
TransDir transDir;
int currentRow = 2, currentColumn = 2, bossKilled = 0,
  transitionTimer = 0, clickTimer = 0, shakeTimer = 0;

boolean isFirst = true, up = false, down = false, left = false,
  right = false, isShooting = false, isPaused = false, isShakeEnable = true;
boolean[] chestLooted = {false, false, false};

boolean[] obsArr;
ArrayList<Mob> mobArr;
ArrayList<Mob>[] mobGridArr;
ArrayList<Bullet> bulletArr = new ArrayList<Bullet>(),
  splitParentArr = new ArrayList<Bullet>();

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

PImage backgroundImage, bossHealthBarFrame, miniMapImage, cursorImage;
PImage[] tiles = new PImage[17], playerImages = new PImage[8], bulletImages = new PImage[6],
  pauseButtonImages = new PImage[3], mobImages = new PImage[18],
  weaponImages = new PImage[4], text = new PImage[7];
PFont mandarinFont;

Music PlayerHurtSound, MonsterHurtSound, RewardSound, WrongSound, ButtonSound,
  TypewritterSound, PlayerDieSound, PlayerFootstepSound, MobDieSound, MobSummonSound,
  MobAttackSound, GunShootSound, GroundSlamSound, FinalDoorSound, BackGroundMusic,
  QuestionShowSound, HealingSound;

//dev testing mode
static boolean devMode = false;
final int devR = 2, devC = 4, devDmg = 100;

public void settings()
{
  fullScreen(P2D);
  noSmooth();
}

void setup()
{
  frameRate(30);
  noCursor();
  ((PGraphicsOpenGL)g).textureSampling(2); 
  initializeGame();
}

void draw()
{
  fullScreenTweak();
  background(0);
  translate(offsetX, offsetY);
  scale(winScale);
  clickTimer = max(clickTimer - 1, 0);

  if(startPanel.nowPage != 1)
  {
    startPanel.draw();
    renderCursor();
    return;
  }
  
  pushMatrix();
  focus();
  shake();
  
  renderBackground();
  renderDoors();
  renderObstacles();

  player.resetIsWalking();
  if(!isPaused && transitionTimer <= 0)
  {
    shakeTimer = max(shakeTimer - 1, 0);
    if(player.isDead()) { gameOver(); }
    player.move();
    player.shoot();
    player.updateReloadTimer();
    player.updateHitTimer();
    player.updateIdleTimer();
    weapon.updateWeapon();
  
    mobsMove();
    clearDeadMobs();
  
    bulletsMove();
    clearHitBullets();
    addSplitBullets();
  }
  renderBullets();
  renderMobs();
  weapon.renderWeapon();
  player.renderPlayer();
  showHint();
  renderBossHealthBar();
  if(!isPaused && transitionTimer <= 0) { particleHandler.move(); }
  popMatrix();
  
  if(player.isLowHealth()) { renderLowHealthEffect(); }
  if(isPaused && cutScene.cutSceneType == null) { renderPauseMask(); }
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
  renderCursor();
}

void keyPressed() { updateDirection(true); }
void keyReleased() { updateDirection(false); }
void mousePressed()
{
  if(!isPaused) { isShooting = true; }
  clickTimer = 10;
}
