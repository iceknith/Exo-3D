using Godot;
using System;

public partial class WaterMultimesh : MultiMeshInstance3D
{

    [Export]
    public float WaterLevel {get; set;} = 0;

    [Export]
    public int MaxMeshCount {get; set;} = 64;

    private int[] AvailableSpace;

    public async override void _Ready()
    {
        base._Ready();
        ConnectSignals();
        AdaptMeshSize();

        // Setting up the multimesh
        Multimesh.InstanceCount = MaxMeshCount;
        Multimesh.VisibleInstanceCount = 0;

        AvailableSpace = new int[MaxMeshCount];
        for (int i = 0; i < MaxMeshCount; i++)
        {
            AvailableSpace[i] = -1;
        }
    }

    void ConnectSignals()
    {
        Terrain.Instance.MeshBlockEntered += OnMeshBlockEntered;
        Terrain.Instance.MeshBlockExited += OnMeshBlockExited;
    }

    void AdaptMeshSize()
    {
        (Multimesh.Mesh as PlaneMesh).Size = Vector2.One * Terrain.Instance.MeshBlockSize;
    }


    void OnMeshBlockEntered(Vector3I blockPos)
    {
        Vector3 position = (Vector3)blockPos * Terrain.Instance.MeshBlockSize;
        // If there is water in this block
        if (position.Y >= WaterLevel &&
            position.Y < WaterLevel + Terrain.Instance.MeshBlockSize)
        {
            position += new Vector3(0.5f,0,0.5f) * Terrain.Instance.MeshBlockSize;
            position.Y = WaterLevel;
            Transform3D transform = new Transform3D(Basis.Identity, position);

            // Check if there are any available spaces
            if (AvailableSpace[0] >= 0)
            {
                // Find the last available space
                int i = 0;
                while (i < MaxMeshCount && AvailableSpace[i] >= 0) { i++; }
                i--;

                // Change the space's transform
                Multimesh.SetInstanceTransform(AvailableSpace[i], transform);

                // Remove the available space
                AvailableSpace[i] = -1;
            }
            // If it not the case and we have space for another visible one, then add one
            else if (Multimesh.VisibleInstanceCount < Multimesh.InstanceCount)
            {
                Multimesh.SetInstanceTransform(Multimesh.VisibleInstanceCount, transform);
                Multimesh.VisibleInstanceCount++;
            }
        }
    }

    void OnMeshBlockExited(Vector3I blockPos)
    {
        Vector3 position = (Vector3)blockPos * Terrain.Instance.MeshBlockSize;
        // If there is water in this block
        if (position.Y >= WaterLevel &&
            position.Y < WaterLevel + Terrain.Instance.MeshBlockSize)
        {
            position += new Vector3(0.5f,0,0.5f) * Terrain.Instance.MeshBlockSize;
            position.Y = WaterLevel;
            Transform3D transform = new Transform3D(Basis.Identity, position);

            // Find the according instance and mark it as available to be overwritten
            int i = 0;
            while (i < MaxMeshCount && Multimesh.GetInstanceTransform(i) != transform) { i++; }

            // Find the last available space
            int j = 0;
            while (j < MaxMeshCount && AvailableSpace[j] >= 0) { j++; }

            // Mark it
            AvailableSpace[j] = i;
        }
    }
}

