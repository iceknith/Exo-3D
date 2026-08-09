using Godot;
using System;

public partial class Water : Node3D
{
    
    [Export]
    public PlaneMesh WaterMesh {get; set;}

    [Export]
    public float WaterLevel {get; set;} = 0;

    public async override void _Ready()
    {
        base._Ready();
        ConnectSignals();
        AdaptMeshSize();
    }

    void ConnectSignals()
    {
        Terrain.Instance.MeshBlockEntered += OnMeshBlockEntered;
        Terrain.Instance.MeshBlockExited += OnMeshBlockExited;
    }

    void AdaptMeshSize()
    {
        WaterMesh.Size = Vector2.One * Terrain.Instance.MeshBlockSize;
    }


    void OnMeshBlockEntered(Vector3I blockPos)
    {
        Vector3 position = (Vector3)blockPos * Terrain.Instance.MeshBlockSize;
        // If there is water in this block
        if (position.Y >= WaterLevel &&
            position.Y < WaterLevel + Terrain.Instance.MeshBlockSize)
        {
            AddChild(CreateNewPlane(position));
        }
    }

    void OnMeshBlockExited(Vector3I blockPos)
    {
        Vector3 position = (Vector3)blockPos * Terrain.Instance.MeshBlockSize;
        // If there is water in this block
        if (position.Y >= WaterLevel &&
            position.Y < WaterLevel + Terrain.Instance.MeshBlockSize)
        {
            // Remove corresponding Water
            GetNode($"{position}")?.QueueFree();
        }
    }

    MeshInstance3D CreateNewPlane(Vector3 pos)
    {
        MeshInstance3D meshInst = new MeshInstance3D();
        meshInst.Name = $"{pos}";
        pos.Y = WaterLevel;
        meshInst.Position = pos + new Vector3(.5f, 0, .5f) * Terrain.Instance.MeshBlockSize;
        meshInst.Mesh = WaterMesh;
        meshInst.CastShadow = GeometryInstance3D.ShadowCastingSetting.Off;
        return meshInst;
    }
}