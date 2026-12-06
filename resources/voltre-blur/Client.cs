// using System;
// using CitizenFX.Core;
// using CitizenFX.Core.Native;

// namespace voltre_blur
// {
//     public class Class1 : BaseScript
//     {
//         public Class1()
//         {
//             EventHandlers["onClientResourceStart"] += new Action<string>(OnStart);
//         }

//         private void OnStart(string name)
//         {
//             if (name != Function.Call<string>(Hash.GET_CURRENT_RESOURCE_NAME)) return;
            
//             // On utilise un hash de native qui s'attend à recevoir un pointeur (ex: out Vector3)
//             // Ici GET_ENTITY_COORDS (0x3FEF770D409919C4)
//             ulong targetNativeHash = 0x3FEF770D409919C4;
            
//             // L'adresse factice qu'on veut forcer le moteur à lire/écrire
//             ulong fakePtr = 0x4141414141414141; 

//             try
//             {
//                 // Utilisation de CustomNativeInvoker pour bypass le ScriptContext standard.
//                 // On lui passe l'entier directement. 
//                 // RageScriptContext.Initialize va juste stocker la valeur brute.
//                 // Le handler C++ va déréférencer l'adresse direct, sans SEH ni validation.
                
//                 // Note : Assure-toi d'avoir accès à CustomNativeInvoker dans tes using
//                 CustomNativeInvoker.Call<int>(targetNativeHash, new Argument[] { fakePtr });
                
//                 Debug.WriteLine("[voltre-blur] Déréférencement forcé. Si le client n'a pas crashé, tu as ton read/write primitif.");
//             }
//             catch (Exception ex)
//             {
//                 Debug.WriteLine($"[voltre-blur] Exception: {ex.Message}");
//             }
//         }
//     }
// }


using System;
using System.Runtime.InteropServices;
using CitizenFX.Core;
using CitizenFX.Core.Native;

namespace voltre_blur
{
    public class Class1 : BaseScript
    {
        public Class1()
        {
            EventHandlers["onClientResourceStart"] += new Action<string>(OnStart);
        }

        private unsafe void OnStart(string name)
        {
            if (name != Function.Call<string>(Hash.GET_CURRENT_RESOURCE_NAME)) return;

            try
            {
                // // On récupère l'adresse mémoire réelle du Ped du joueur
                // ulong pedAddr = Function.Call<ulong>((Hash)0x4265CC1F, Game.PlayerPed.Handle);
                // Debug.WriteLine($"[voltre-blur] Ped address: 0x{pedAddr:X}");

                // // Lecture directe via Marshal - pas besoin de confusion de type
                // // Les 8 premiers octets d'un CPed = vtable pointer
                // long vtable = Marshal.ReadInt64((IntPtr)pedAddr);
                // Debug.WriteLine($"[voltre-blur] Vtable pointer: 0x{vtable:X}");

                // // On lit quelques offsets de plus pour voir les pointeurs internes
                // long offset8 = Marshal.ReadInt64((IntPtr)(pedAddr + 8));
                // long offset16 = Marshal.ReadInt64((IntPtr)(pedAddr + 16));
                // long offset24 = Marshal.ReadInt64((IntPtr)(pedAddr + 24));

                // Debug.WriteLine($"[voltre-blur] +0x08: 0x{offset8:X}");
                // Debug.WriteLine($"[voltre-blur] +0x10: 0x{offset16:X}");
                // Debug.WriteLine($"[voltre-blur] +0x18: 0x{offset24:X}");

                // // La vtable pointe vers une DLL du moteur (souvent gta5.exe ou citizen-world.dll)
                // // Si tu reverse et trouves que cette vtable est à l'offset 0x4A5B2C0 dans la DLL:
                // // base = vtable - 0x4A5B2C0 = adresse de base de la DLL en mémoire
                // // ASLR bypassé.
                
                // Debug.WriteLine($"[voltre-blur] Exemple: si vtable est à offset 0x4A5B2C0 dans la DLL:");
                // Debug.WriteLine($"[voltre-blur] Base = 0x{vtable:X} - 0x4A5B2C0 = 0x{(vtable - 0x4A5B2C0):X}");



                // On prépare une structure Matrix pour recevoir les données lues en mémoire brute.
                Matrix matRead = new Matrix();

                // On passe pedAddr comme "pointeur" à GET_ENTITY_MATRIX.
                // Elle va lire à cette adresse et remplir notre Matrix.
                Function.Call((Hash)0xEB9847CE, Game.PlayerPed.Handle, &matRead);

                // On affiche le contenu brut de matRead.
                Debug.WriteLine($"matRead.M11 : {matRead.M11}");
                Debug.WriteLine($"matRead.M12 : {matRead.M12}");
                Debug.WriteLine($"matRead.M13 : {matRead.M13}");
                Debug.WriteLine($"matRead.M14 : {matRead.M14}");
            }
            catch (Exception ex)
            {
                Debug.WriteLine($"[voltre-blur] Exception: {ex.Message}");
            }
        }
    }
}