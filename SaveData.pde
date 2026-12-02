import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import java.io.FileWriter;
import java.io.FileReader;
import java.io.IOException;

public class SaveManager
{
  private String filePath = dataPath("mapdata/Data.json");
  Gson gson = new GsonBuilder().setPrettyPrinting().create(); 
  
  public void initializeData()
  {
    saveIntoData(new MapData()); 
  }
  
  public MapData loadFromData()
  {  
    try (FileReader reader = new FileReader(filePath))
    {
      MapData newMapData = gson.fromJson(reader, MapData.class);
      return newMapData;
    }
    catch (IOException e)
    {
      System.out.println("File path doesn't exist.");
      return null;
    }
  }
  
  public void saveIntoData(MapData mapData)
  {
    try (FileWriter writer = new FileWriter(filePath))
    { 
      gson.toJson(mapData, writer);
    }
    catch (IOException e)
    {
      System.out.println("File path doesn't exist.");
    }
  }
}

public class MapData
{
  private int[][] roomDistData = new int[5][5];
  private MobData[][][] mobData = new MobData[5][5][0];
  private ObstacleData[][][] obsData = new ObstacleData[5][5][0];
  
  public MapData()
  {
    for(int i=0; i < this.roomDistData.length; i++)
    {
      for(int j=0; j < this.roomDistData[i].length; j++)
      {
        this.roomDistData[i][j] = -1;
      }
    }
  }
  
  public int[][] getRoomDistData() { return roomDistData; }
  public MobData[][][] getMobData() { return mobData; }
  public ObstacleData[][][] getObsData() { return obsData; }
}

public class MobData
{
  private int mobRow=0;
  private int mobColumn=0;
  private int mobHealth=10;
  
  public MobData(int inputRow, int inputColumn, int inputHealth)
  {
    this.mobRow = inputRow;
    this.mobColumn = inputColumn;
    this.mobHealth = inputHealth;
  }
  
  public int getMobRow() { return mobRow; }
  public int getMobColumn() { return mobColumn; }
  public int getMobHealth() { return mobHealth; }
  
  public void setMobHealth(int value) { mobHealth = value; }
}

public class ObstacleData
{
  private int obsRow=0;
  private int obsColumn=0;
  private int obsType=0;
  
  public ObstacleData(int inputRow, int inputColumn, int inputType)
  {
    this.obsRow = inputRow;
    this.obsColumn = inputColumn;
    this.obsType = inputType;
  }
  
  public int getObsRow() { return obsRow; }
  public int getObsColumn() { return obsColumn; }
  public int getObsType() { return obsType; }
}
