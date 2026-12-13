
public class Player
{
  private float playerX=0, playerY=0, playerSize=0;
  private float speed = 10;
  private int playerHealth = 0;
  private int maxPlayerHealth = 100;
  private int preRow = 0, preColumn = 0, distLimit = 3;
  private int playerAmmos = 0, reloadTimer = 0, hitTimer = 0, idleTimer = 0, facing = 0;
  private boolean isReloading = false, canRevive = false, isWalking = false;
  private int maxAmmos = 6, bulletDamage = 10, reloadDuration = 35;
  private int revivePercentage = 0, vulnerDuration = 10, regenPosibility = 0;
  private final boolean[][] isBounces =
    {{false}, {false, false}, {false, false, false}, {false, true, false}};
  // we can consider doing acceleration to get smoother movement?
  
  public Player()
  {
    this.playerSize = gridSize;
    this.playerX = (width - playerSize) / 2;
    this.playerY = (height - playerSize) / 2;
    this.preRow = (int)((playerY + playerSize / 2) / gridSize);
    this.preColumn = (int)((playerX + playerSize / 2) / gridSize);
    playerHealth = maxPlayerHealth;
    playerAmmos = maxAmmos;
    reloadTimer = reloadDuration;
    isShooting = false;
    if(devMode) { bulletDamage = devDmg; }
  }
  
  public void move()
  {
    facing = 0;
    isWalking = false;
    if(up) { player.moveUp(); }
    if(down) { player.moveDown(); }
    if(left) { player.moveLeft(); }
    if(right) { player.moveRight(); }
    if(isWalking && frameCount % 6 == 3) { PlayerFootstepSound.Play(); }
  }
  
  public void moveUp()
  {
    facing = 2;
    idleTimer = 0;
    isWalking = true;
    if(isTouchingPoint(width / 2, gridSize * 1.5) &&
      hasTopRoom() && mobArr.isEmpty() && legMob == null)
    { 
      startRoomTransition(TransDir.TUP);
      updateMobsPath();
      return;
    }
    float nextY = playerY - speed;
    int nextRow = (int)(nextY / gridSize),
      leftColumn = (int)(playerX / gridSize),
      rightColumn = (int)((playerX + playerSize - 1) / gridSize);
    boolean leftBlocked = isObstacle(nextRow, leftColumn),
      rightBlocked = isObstacle(nextRow, rightColumn);
    if(!leftBlocked && !rightBlocked)
    {
      playerY = nextY;
      checkManhaDist();
    }
    else
    {
      playerY = nextRow * gridSize + playerSize;
      float tolerance = speed / 2 + 1;
      if(abs(playerX - leftColumn * gridSize) <= tolerance
        || abs(playerX + playerSize - rightColumn * gridSize) <= tolerance)
      {
        playerX = leftColumn * gridSize;
      }
    }
  }
  public void moveDown()
  {
    facing = 0;
    isWalking = true;
    if(isTouchingPoint(width / 2, height - gridSize * 1.5) &&
      hasBottomRoom() && mobArr.isEmpty() && legMob == null)
    { 
      startRoomTransition(TransDir.TDOWN);
      updateMobsPath();
      return;
    }
    float nextY = playerY + speed;
    int nextRow = (int)((nextY + playerSize) / gridSize),
      leftColumn = (int)(playerX / gridSize),
      rightColumn = (int)((playerX + playerSize - 1) / gridSize);
    if(!isObstacle(nextRow, leftColumn) &&
      !isObstacle(nextRow, rightColumn))
    {
      playerY = nextY;
      checkManhaDist();
    }
    else
    {
      playerY = (nextRow - 1) * gridSize;
      float tolerance = speed / 2 + 1;
      if(abs(playerX - leftColumn * gridSize) <= tolerance
        || abs(playerX + playerSize - rightColumn * gridSize) <= tolerance)
      {
        playerX = leftColumn * gridSize;
      } 
    }
  }
  public void moveLeft()
  {
    facing = 3;
    idleTimer = 0;
    isWalking = true;
    if(isTouchingPoint(gridSize * 1.5, height / 2) &&
      hasLeftRoom() && mobArr.isEmpty() && legMob == null)
    { 
      startRoomTransition(TransDir.TLEFT);
      updateMobsPath();
      return;
    }
    float nextX = playerX - speed;
    int nextColumn = (int)(nextX / gridSize),
      topRow = (int)(playerY / gridSize),
      bottomRow = (int)((playerY + playerSize - 1) / gridSize);
    if(!isObstacle(topRow, nextColumn) &&
      !isObstacle(bottomRow, nextColumn))
    {
      playerX = nextX;
      checkManhaDist();
    }
    else { playerX = nextColumn * gridSize + playerSize; }
  }
  public void moveRight()
  {
    facing = 1;
    idleTimer = 0;
    isWalking = true;
    if(isTouchingPoint(width - gridSize * 1.5, height / 2) &&
      hasRightRoom() && mobArr.isEmpty() && legMob == null)
    { 
      startRoomTransition(TransDir.TRIGHT);
      updateMobsPath();
      return;
    }
    float nextX = playerX + speed;
    int nextColumn = (int)((nextX + playerSize) / gridSize),
      topRow = (int)(playerY / gridSize),
      bottomRow = (int)((playerY + playerSize - 1) / gridSize);
    if(!isObstacle(topRow, nextColumn) &&
      !isObstacle(bottomRow, nextColumn))
    {
      playerX = nextX;
      checkManhaDist();
    }
    else { playerX = (nextColumn - 1) * gridSize; }
  }
  
  private void checkManhaDist()
  {
    int curRow = (int)((playerY + playerSize / 2) / gridSize),
      curColumn = (int)((playerX + playerSize / 2) / gridSize);
    int manhaDist = abs(curRow - preRow) + abs(curColumn - preColumn);
    if(manhaDist >= distLimit)
    {
      updateMobsPath();
      preRow = curRow;
      preColumn = curColumn;
    }
  }
  
  private boolean isTouchingPoint(float pointX, float pointY)
  {
    return ((playerX < pointX) && (playerX + playerSize > pointX)
          && (playerY < pointY) && (playerY + playerSize > pointY));
  }
  
  public void updateMobsPath()
  {
    for(Mob mob: mobArr)
    {
      if(!mob.canSeePlayer()) { mob.resetPath(); }
    }
  }
  
  public void physicsUpgrade(int level)
  {
    canRevive = true;
    revivePercentage = 50 + 25 * level;
  }
  
  public void mathUpgrade(int level)
  {
    if(level >= 0) { vulnerDuration += 4;}
    if(level >= 1)
    {
      maxAmmos += 2;
      playerAmmos = maxAmmos;
      reloadDuration -= 10;
      reloadTimer = reloadDuration;
    }
    if(level >= 2)
    {
      maxPlayerHealth += 50;
      addPlayerHealth(50);
    }
  }
  
  public void chemistryUpgrade(int level)
  {
    regenPosibility = 1 + 2 * level;
  }
  
  public void shoot()
  {
    if(transitionTimer > 0 || cutScene.getCutSceneType() != null
      || isPaused || !isShooting) { return; }
    idleTimer = 0;
    if(playerAmmos > 0)
    {
      spreadShoot(isBounces[weapon.getWeaponLevel()]);
      GunShootSound.Play();
      playerAmmos -= 1;
      if(playerAmmos <= 0) { isReloading = true; }
    }
    isShooting = false;
  }
  
  private void spreadShoot(boolean[] isBounce)
  {
    int steps = isBounce.length;
    float centerX = playerX + playerSize / 2, centerY = playerY + playerSize / 2;
    float targetAngle = atan2(mouseY - centerY, mouseX - centerX), spreadAngle = PI / 13;
    for(int i = 0; i < steps; i++)
    {
      float thisAngle = targetAngle + (i - (steps - 1) / 2.0f) * spreadAngle;
      bulletArr.add(
        new Bullet(centerX  + gridSize * 0.75 * cos(targetAngle) - 15,
          centerY + gridSize * 0.75 * sin(targetAngle) - 15,
          centerX + gridSize * 2 * cos(thisAngle) - 15,
          centerY + gridSize * 2 * sin(thisAngle) - 15,
          bulletDamage, isBounce[i]? 2 : 0, TargetType.MOBS));
    }
  }
  
  public void updateReloadTimer()
  {
    if(isReloading)
    {
      reloadTimer -= 1;
      playerAmmos = 0;
      if(reloadTimer == 0)
      {
        playerAmmos = maxAmmos;
        reloadTimer = reloadDuration;
        isReloading = false;
      }
    }
  }
  
  public void renderPlayer()
  {
    noStroke();
    int thisImageIndex = (isWalking && frameCount % 20 < 10)? facing * 2 + 1 : facing * 2;
    if(idleTimer > 60 && idleTimer % 40 < 20) thisImageIndex = 1;
    image(playerImages[thisImageIndex], playerX, playerY, playerSize, playerSize);
    if(hitTimer > 0)
    {
      blendMode(SUBTRACT);
      if(hitTimer > vulnerDuration - 4) { tint(#0B8AA2); }
      else
      {
        blendMode(SUBTRACT);
        if(hitTimer % 4 < 2) { tint(#071034); }
        else { tint(#0F226A); }
      }
      image(playerImages[thisImageIndex], playerX, playerY, playerSize, playerSize);
      noTint();
      blendMode(BLEND);
    }
    displayHealthPointBar();
    displayAmmosBar();
  }
  
  private void displayHealthPointBar()
  {
    fill(#204D17);
    if(hitTimer <= 10 && hitTimer > 6) { fill(#16400D); }
    rect(playerX - 5, playerY - gridSize / 5 - 17,
      gridSize + 10, gridSize / 5);
    fill(#2EDB09);
    if(hitTimer <= 10 && hitTimer > 6) { fill(#40A52A); }
    rect(playerX, playerY - gridSize / 5 - 13,
      gridSize * ((float)playerHealth / maxPlayerHealth), gridSize / 10);
  }
  private void displayAmmosBar()
  {
    fill(#E8B125);
    float barThickness = gridSize / 20;
    rect(playerX + 5, playerY - barThickness - 7,
      gridSize - 10, barThickness);
    rect(playerX + 5, playerY - barThickness - 10,
      barThickness, barThickness * 2.5);
    rect(playerX + gridSize - 8, playerY - barThickness - 10,
      barThickness, barThickness * 2.5);
    fill(#FAD605);
    if(isReloading)
    {
      rect(playerX + 7 + (gridSize - 17) * ((reloadDuration - reloadTimer) / (float)reloadDuration), 
        playerY - barThickness - 10, barThickness, barThickness * 2.5);
    }
    else
    {
      rect(playerX + 9, playerY - barThickness - 9,
        (gridSize - 17) * ((float)playerAmmos / maxAmmos), barThickness * 2);
    }
  }
  
  public boolean isDead() { return playerHealth <= 0; }
  
  public float getPlayerX() { return playerX; }
  public float getPlayerY() { return playerY; }
  public float getPlayerSize() { return playerSize; }
  public int getMaxPlayerHealth() { return maxPlayerHealth; }
  public int getRegenPosibility() { return regenPosibility; }
  public int getFacing() { return facing; }
  public boolean isLowHealth() { return playerHealth < maxPlayerHealth * 0.2; }
  
  public void setPlayerX(float inputValue) { this.playerX = inputValue; }
  public void setPlayerY(float inputValue) { this.playerY = inputValue; }
  public void setFacing(int inputValue) { this.facing = inputValue; }
  public void gotHit() { if(hitTimer == 0) { hitTimer = vulnerDuration; }}
  public void updateHitTimer() { hitTimer = max(hitTimer - 1, 0); }
  public void updateIdleTimer()
  {
    idleTimer += 1;
    if(idleTimer > 100) { idleTimer = 61; }
  }
  public void resetIsWalking() { isWalking = false; }
  public void reload()
  {
    if(playerAmmos != maxAmmos && !isReloading)
    {
      this.isReloading = true;
      ButtonSound.Play();
    }
  }
  public void addPlayerHealth(int inputValue)
  {
    if(inputValue == 0) { return; }
    if(hitTimer == 0 || inputValue > 0)
    {
      this.playerHealth = min(max(playerHealth + inputValue, 0), maxPlayerHealth);
    }
    if(isDead() && canRevive)
    {
      canRevive = false;
      playerHealth = int(maxPlayerHealth * revivePercentage / 100.0);
      int steps = 8;
      float centerX = playerX + playerSize / 2, centerY = playerY + playerSize / 2, d = gridSize * 2;
      for(int i = 0; i < steps; i++)
      {
        particleHandler.addHealing(centerX + d * cos(TWO_PI / steps * i),
          centerY + d * sin(TWO_PI / steps * i));
      }
    }
    float centerX = playerX + playerSize / 2,
      centerY = playerY + playerSize / 2;
    if(inputValue > 0)
    {
      particleHandler.addHealing(centerX, centerY);
      HealingSound.Play();
    }
    else { particleHandler.addBleed(centerX, centerY); }
  }
}

public class Weapon
{
  private float weaponX = 0, weaponY = 0, weaponSize = 0;
  private float angle = 0;
  private float holdDistance = 0;
  private int weaponLevel = 0;
  private final int maxWeaponLevel = 3;
  
  public Weapon()
  {
    this.weaponSize = gridSize * 0.6;
    this.holdDistance = gridSize * 0.9;
    updateWeapon();
  }

  public void updateWeapon()
  {
    weaponX = player.getPlayerX() + player.getPlayerSize() / 2;
    weaponY = player.getPlayerY() + player.getPlayerSize() / 2;
    angle = atan2(mouseY - weaponY, mouseX - weaponX);
    weaponY -= sqrt(abs(23 - frameCount % 46) * 1.2);
  }

  public void renderWeapon()
  {
    pushMatrix();
    pushStyle();
    translate(weaponX + holdDistance * cos(angle), weaponY + holdDistance * sin(angle));
    //rotate(angle);
    //if(abs(angle) > HALF_PI) { scale(1, -1); }
    //translate(holdDistance, 0);
    PImage currentImage = weaponImages[weaponLevel];
    imageMode(CENTER);
    if(currentImage != null) { image(currentImage, 0, 0, weaponSize, weaponSize); }
    else
    {
      fill(200);
      rect(0, 0, weaponSize, weaponSize);
    }
    popStyle();
    popMatrix();
  }
  public float getAngle() { return angle; }
  public float getWeaponSize() { return weaponSize; }
  public int getWeaponLevel() { return weaponLevel; }
  
  public void upgradeWeapon() { weaponLevel = min(weaponLevel + 1, maxWeaponLevel); }
}
