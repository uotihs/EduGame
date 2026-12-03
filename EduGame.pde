SaveManager saver;
MapData mapData;
int[][] roomDisData;
MobData[][][] mobData;
ObstacleData[][][] obsData;

boolean[] obsArr;
final int rows = 7, columns = 9;

float gridSize, transitionTimer = 0;
TransDir transDir;
int currentRow = 2, currentColumn = 2, bossKilled = 0;
Player player;
Weapon weapon;
Mob legMob = null;
Boss boss = null;
CutScene cutScene;
Particles particleHandler;
boolean up = false, down = false, left = false,
  right = false, isShooting = false, isPaused = false;

ArrayList<Mob> mobArr;
ArrayList<Mob>[] mobGridArr;
ArrayList<Bullet> bulletArr = new ArrayList<Bullet>(),
  splitParentArr = new ArrayList<Bullet> ();

PImage backgroundImage, playerImage, bossHealthBarFrame, miniMapImage;
PImage[] tiles = new PImage[16], bulletImages = new PImage[6], pauseButtonImages = new PImage[3],
  mobImages = new PImage[18], weaponImages = new PImage[4], wordCards = new PImage[3];
PFont mandarinFont;

StartPanel startPanel;
basicScenePauseUI bsPUI;
basicSceneUI bsUI; 

void setup()
{
  size(935, 765);
  initializeGame();
}

void draw()
{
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
  renderBossHealthBar();
  if(!isPaused && transitionTimer <= 0) { particleHandler.move(); }
  
  popMatrix();
  
  if(isPaused && cutScene.cutSceneType == null) { renderMask(); }
  bsUI.printUI();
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
}

void keyPressed() { updateDirection(true); }
void keyReleased() { updateDirection(false); }
void mousePressed() { if(!isPaused) { isShooting = true; } }
