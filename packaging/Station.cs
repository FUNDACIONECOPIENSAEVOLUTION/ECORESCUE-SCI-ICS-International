using System;
using System.IO;
using System.Diagnostics;
using System.Drawing;
using System.Windows.Forms;
using System.Net;
using System.Net.NetworkInformation;
using System.Net.Sockets;
using System.Threading.Tasks;
using System.Collections.Generic;

class Station : Form {
 readonly string root=AppDomain.CurrentDomain.BaseDirectory;
 readonly string data=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"ECORESCUE","field-tls");
 readonly ComboBox ips=new ComboBox(), bands=new ComboBox();
 readonly Label status=new Label(), address=new Label();
 readonly Button start=new Button(), demo=new Button(), stop=new Button(), settings=new Button(), refresh=new Button(), ca=new Button(), open=new Button();
 Process server;
 string url;
 bool busy;
 [STAThread] static void Main(){Application.EnableVisualStyles();Application.SetCompatibleTextRenderingDefault(false);Application.Run(new Station());}
 Station(){
  Text="ECORESCUE | Estación operativa"; ClientSize=new Size(650,450);MinimumSize=new Size(650,450);StartPosition=FormStartPosition.CenterScreen;Font=new Font("Segoe UI",10);
  try{Icon=System.Drawing.Icon.ExtractAssociatedIcon(Application.ExecutablePath);}catch{}
  var panel=new FlowLayoutPanel{Dock=DockStyle.Fill,FlowDirection=FlowDirection.TopDown,WrapContents=false,AutoScroll=true,Padding=new Padding(20)};
  Controls.Add(panel);panel.Controls.Add(new Label{Text="ECORESCUE",Font=new Font("Segoe UI",23,FontStyle.Bold),AutoSize=true,ForeColor=Color.Teal});
  panel.Controls.Add(new Label{Text="Estación local · Red operativa y cámaras",AutoSize=true});
  panel.Controls.Add(new Label{Text="Banda del punto de acceso (configúrela en Windows)",AutoSize=true});
  bands.DropDownStyle=ComboBoxStyle.DropDownList;bands.Items.AddRange(new object[]{"2.4 GHz","5 GHz","Automática"});bands.SelectedIndex=0;bands.Width=560;panel.Controls.Add(bands);
  Add(panel,settings,"1. Configurar zona Wi-Fi de Windows",delegate{string ssid=SSID();MessageBox.Show("Configure el nombre "+ssid+", una contraseña privada y la banda elegida. Active la zona móvil y vuelva aquí.","Red operativa");Process.Start(new ProcessStartInfo("ms-settings:network-mobilehotspot"){UseShellExecute=true});});
  panel.Controls.Add(new Label{Text="2. Seleccione la IPv4 del adaptador de la zona móvil",AutoSize=true});
  ips.DropDownStyle=ComboBoxStyle.DropDownList;ips.Width=560;panel.Controls.Add(ips);
  Add(panel,refresh,"Actualizar adaptadores",delegate{LoadIPs();});
  Add(panel,start,"3. Iniciar estación HTTPS para celulares",async delegate{await StartStation(true);});
  Add(panel,demo,"Abrir demostración solo en este computador",async delegate{await StartStation(false);});
  Add(panel,open,"Abrir puesto de comando",delegate{if(url!=null)Process.Start(new ProcessStartInfo(url){UseShellExecute=true});});
  Add(panel,ca,"Ver certificado público para celular de prueba",delegate{string p=Path.Combine(data,"CA","rootCA.pem");if(File.Exists(p))Process.Start("explorer.exe","/select,\""+p+"\"");else MessageBox.Show("Primero inicie la estación HTTPS.");});
  Add(panel,stop,"Detener estación",delegate{StopServer();status.Text="Estación detenida.";});
  address.AutoSize=true;panel.Controls.Add(address);status.MaximumSize=new Size(560,0);status.AutoSize=true;panel.Controls.Add(status);status.Text="Seleccione demostración o configure la red operativa.";LoadIPs();UpdateButtons();
  FormClosing+=delegate(object o,FormClosingEventArgs e){if(busy){e.Cancel=true;return;}if(server!=null&&!server.HasExited&&MessageBox.Show("¿Detener la estación y cerrar?","ECORESCUE",MessageBoxButtons.YesNo)!=DialogResult.Yes){e.Cancel=true;return;}StopServer();};
 }
 void Add(FlowLayoutPanel p,Button b,string text,EventHandler action){b.Text=text;b.Width=560;b.Height=33;b.Click+=action;p.Controls.Add(b);}
 string SSID(){return bands.SelectedIndex==1?"ECORESCUE-OPERACIONES-5":bands.SelectedIndex==2?"ECORESCUE-OPERACIONES":"ECORESCUE-OPERACIONES-24";}
 class Address {public string IP,Name;public override string ToString(){return Name+" — "+IP;}}
 void LoadIPs(){ips.Items.Clear();foreach(var n in NetworkInterface.GetAllNetworkInterfaces()){if(n.OperationalStatus!=OperationalStatus.Up)continue;foreach(var a in n.GetIPProperties().UnicastAddresses){if(a.Address.AddressFamily!=AddressFamily.InterNetwork||IPAddress.IsLoopback(a.Address)||a.Address.ToString().StartsWith("169.254."))continue;ips.Items.Add(new Address{IP=a.Address.ToString(),Name=n.Name});}}if(ips.Items.Count>0)ips.SelectedIndex=0;}
 void UpdateButtons(){bool active=server!=null&&!server.HasExited;start.Enabled=demo.Enabled=settings.Enabled=refresh.Enabled=ips.Enabled=bands.Enabled=!busy&&!active;open.Enabled=stop.Enabled=active&&!busy;ca.Enabled=!busy;}
 static void Run(string file,string args,string caroot){var p=new ProcessStartInfo(file,args){UseShellExecute=false,CreateNoWindow=true};p.EnvironmentVariables["CAROOT"]=caroot;using(var proc=Process.Start(p)){proc.WaitForExit();if(proc.ExitCode!=0)throw new Exception("mkcert no completó la operación ("+proc.ExitCode+").");}}
 static string Q(string s){return "\""+s+"\"";}
 async Task StartStation(bool field){
  var selected=ips.SelectedItem as Address;
  if(field&&selected==null){MessageBox.Show("Seleccione la IP de la zona móvil.");return;}
  string ip=field?selected.IP:"127.0.0.1",ssid=SSID();
  if(field&&MessageBox.Show("Confirme que "+ip+" corresponde a "+ssid+". Se creará una CA local de prueba y se instalará en Windows para HTTPS. Solo use equipos controlados; no comparta claves privadas. ¿Autoriza?","Permiso HTTPS",MessageBoxButtons.YesNo,MessageBoxIcon.Warning)!=DialogResult.Yes)return;
  busy=true;UpdateButtons();status.Text="Preparando estación...";
  try{
   string endpoint=(field?"https":"http")+"://"+ip+":"+(field?"8443":"8080");
   await Task.Run(delegate{
    var p=new ProcessStartInfo(Path.Combine(root,"node.exe"),"server.cjs"){WorkingDirectory=root,UseShellExecute=false,CreateNoWindow=true};
    p.EnvironmentVariables["PORT"]=field?"8443":"8080";p.EnvironmentVariables["ECORESCUE_BIND"]=ip;
    foreach(string k in new[]{"ECORESCUE_TLS_KEY","ECORESCUE_TLS_CERT","ECORESCUE_SSID"})p.EnvironmentVariables.Remove(k);
    if(field){
     Directory.CreateDirectory(data);string caroot=Path.Combine(data,"CA");Directory.CreateDirectory(caroot);
     string cert=Path.Combine(data,ip+".pem"),key=Path.Combine(data,ip+"-key.pem"),mk=Path.Combine(root,"mkcert.exe");
     Run(mk,"-install",caroot);
     if(!File.Exists(cert)||!File.Exists(key))Run(mk,"-cert-file "+Q(cert)+" -key-file "+Q(key)+" "+ip,caroot);
     p.EnvironmentVariables["ECORESCUE_TLS_CERT"]=cert;p.EnvironmentVariables["ECORESCUE_TLS_KEY"]=key;p.EnvironmentVariables["ECORESCUE_SSID"]=ssid;
    }
    server=Process.Start(p);
    bool ready=false;
    for(int i=0;i<20;i++){if(server.HasExited)throw new Exception("El servidor se cerró; revise si el puerto está ocupado.");try{var req=(HttpWebRequest)WebRequest.Create(endpoint+"/api/local-info");req.Proxy=null;req.Timeout=1500;using(var res=req.GetResponse())using(var rd=new StreamReader(res.GetResponseStream())){string body=rd.ReadToEnd();if(body.Contains("\"localAssets\":true")){ready=true;break;}}}catch(WebException){}System.Threading.Thread.Sleep(500);}
    if(!ready)throw new Exception("No fue posible verificar la estación. No ignore errores de certificado.");
   });
   url=endpoint;address.Text=endpoint;status.Text=field?"Conecte el celular a "+ssid+". Confíe únicamente en la CA pública de prueba autorizada. En la estación active la sala e invite al participante.":"Demostración local; no recibe celulares.";Process.Start(new ProcessStartInfo(url){UseShellExecute=true});
  }catch(Exception e){StopServer();status.Text=e.Message;MessageBox.Show(e.Message,"ECORESCUE",MessageBoxButtons.OK,MessageBoxIcon.Error);}finally{busy=false;UpdateButtons();}
 }
 void StopServer(){if(server!=null){try{if(!server.HasExited)server.Kill();}catch{}server.Dispose();server=null;}url=null;address.Text="";UpdateButtons();}
}
