using Godot;

public partial class Terrain : VoxelTerrain
{
    private static Terrain instance = null;
    public static Terrain Instance {get {return instance;}}

    public Terrain()
    {
        // Create singleton
        if (instance != null)
        {
            GD.PushError("A terrain instance already exists, will cause serious problem !");
        }
        instance = this;
    }

    public override void _Ready()
    {
        base._Ready();
    }
}
