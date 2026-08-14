% Biomecanica
% Esta rutina realiza el modelo biomecanico de Davis y calcula angulos
% argiculares y momentos netos musculares
% Gonzalez Viduzzi, Dalmacio - 12/03/2025

clear all

% Lectura de los archivos

Archivo = 'D:/Yisu/Facultad/Biomecánica/TP_Integrador/0040_Davis_MarchaDavis_Walking11b2021.c3d';
h = btkReadAcquisition(Archivo);
[marcadores,informacionCine] = btkGetMarkers(h);
[Fuerzas,informacionFuerzas] = btkGetForcePlatforms(h);
Antropometria = btkFindMetaData(h,'Antropometria');
Eventos = btkGetEvents(h);

% Recorte y lectura de marcadores

fm = informacionCine.frequency(1);

%Left Heel Strike 1
%Apoyo talon izquierdo 1 - personas no patologicas ya que no todas
%las personas apoyan el talon como contacto inicial
LHS1 = round(Eventos.Izquierdo_LHS(1)*fm); %Le pongo round porque el valor de muestra no me da entero
LHS2 = round(Eventos.Izquierdo_LHS(2)*fm);
%Left toe off - despegue pie derecho
LTO = round(Eventos.Izquierdo_LTO*fm);

%Right Heel Strike 1
RHS1 = round(Eventos.Derecho_RHS(1)*fm);
RHS2 = round(Eventos.Derecho_RHS(2)*fm);
%Right toe off - despegue pie derecho
RTO = round(Eventos.Derecho_RTO*fm);

inicio = LHS1;
fin = RHS2;

%Lectura de datos antopometricos

altura = Antropometria.children.ALTURA.info.values/100;%cm a m

pelvis = Antropometria.children.PROFUNDIDAD_PELVIS.info.values/100;%cm a m

A1 = Antropometria.children.PESO.info.values;%Kg
A2 = Antropometria.children.LONGITUD_ASIS.info.values/100;%cm a m
                                                          %ASIS = EASIS =
                                                          %ESPINA ILIACA
                                                          %ANTEROSUPERIOR
A7 = Antropometria.children.LONGITUD_PIERNA_DERECHA.info.values/100;%cm a m
A8 = Antropometria.children.LONGITUD_PIERNA_IZQUIERDA.info.values/100;%cm a m

A11 = Antropometria.children.DIAMETRO_RODILLA_DERECHA.info.values/100;%cm a m
A12 = Antropometria.children.DIAMETRO_RODILLA_IZQUIERDA.info.values/100;%cm a m

A13 = Antropometria.children.LONGITUD_PIE_DERECHO.info.values/100;%cm a m
A14 = Antropometria.children.LONGITUD_PIE_IZQUIERDO.info.values/100;%cm a m

A15 = Antropometria.children.ALTURA_MALEOLOS_DERECHO.info.values/100;%cm a m
A16 = Antropometria.children.ALTURA_MALEOLOS_IZQUIERDO.info.values/100;%cm a m

A17 = Antropometria.children.ANCHO_MALEOLOS_DERECHO.info.values/100;%cm a m
A18 = Antropometria.children.ANCHO_MALEOLOS_IZQUIERDO.info.values/100;%cm a m

A19 = Antropometria.children.ANCHO_PIE_DERECHO.info.values/100;%cm a m
A20 = Antropometria.children.ANCHO_PIE_IZQUIERDO.info.values/100;%cm a m

% Recorte de marcadores
%Hay que tener cuiado con el filtro ya que los NaN hacen que el
%filtro no funcione (hace NaN a todos los datos posteriores)

p1 = marcadores.r_met(inicio:fin,:);        %cabeza del 2do metatarsiano derecho
p2 = marcadores.r_heel(inicio:fin,:);       %talon derecho
p3 = marcadores.r_mall(inicio:fin,:);       %maleolo lateral derecho

p4 = marcadores.r_bar_2(inicio:fin,:);      %banda tibial derecha
p5 = marcadores.r_knee_1(inicio:fin,:);     %epicondilo femoral derecho
p6 = marcadores.r_bar_1(inicio:fin,:);      %banda femoral derecha

p7 = marcadores.r_asis(inicio:fin,:);       %EIAS derecha
p8 = marcadores.l_met(inicio:fin,:);        %cabeza del 2do metatarsiano izquierdo
p9 = marcadores.l_heel(inicio:fin,:);       %talon izquierdo

p10 = marcadores.l_mall(inicio:fin,:);      %maleolo lateral izquierdo
p11 = marcadores.l_bar_2(inicio:fin,:);     %banda tibial izquierda
p12 = marcadores.l_knee_1(inicio:fin,:);    %epicondilo femoral izquierdo

p13 = marcadores.l_bar_1(inicio:fin,:);     %banda femoral izquierda
p14 = marcadores.l_asis(inicio:fin,:);      %EIAS izquierda
p15 = marcadores.sacrum(inicio:fin,:);      %sacro

%Filtrado de marcadores
                        %fm - frec de muestreo
fe = fm/2;              %frec de Nyquist
wn = 10/fe;             %elijo frec de corte - 10Hz
[B,A] = butter(2,wn);   %FILTRO BUTTERWORTH
                        %help butter

for i=1:3               %help filtfilt
    p1(:,i) = filtfilt(B,A,p1(:,i));
    p2(:,i) = filtfilt(B,A,p2(:,i));
    p3(:,i) = filtfilt(B,A,p3(:,i));
    p4(:,i) = filtfilt(B,A,p4(:,i));
    p5(:,i) = filtfilt(B,A,p5(:,i));
    p6(:,i) = filtfilt(B,A,p6(:,i));
    p7(:,i) = filtfilt(B,A,p7(:,i));
    p8(:,i) = filtfilt(B,A,p8(:,i));
    p9(:,i) = filtfilt(B,A,p9(:,i));
    p10(:,i) = filtfilt(B,A,p10(:,i));
    p11(:,i) = filtfilt(B,A,p11(:,i));
    p12(:,i) = filtfilt(B,A,p12(:,i));
    p13(:,i) = filtfilt(B,A,p13(:,i));
    p14(:,i) = filtfilt(B,A,p14(:,i));
    p15(:,i) = filtfilt(B,A,p15(:,i));
end

% figure;
% plot(p10(:,1)); hold on; plot(p3(:,1),'r');
% title('Trayectoria sobre el eje X de los marcadores del tobillo');
% legend('Marcador del tobillo izquierdo','Marcador del tobillo derecho');
% xlabel('Frame');
% ylabel('m');
% grid on;



%%
% INICIO DE CALCULOS
%%
%PELVIS
%Calculo de vpelvis
Avp = p14-p7;               %[x, y, z]
Bvp = Avp.^2;                %[x^2, y^2, z^2]
normvp = sqrt(sum(Bvp,2));  %sqrt(x^2 + y^2 + z^2)
vpelvis = Avp ./ normvp;
%Calculo de wpelvis
Aw = p7 - p15;
Bw = (p14 - p15);
Cw = cross(Aw, Bw);
normwp = sqrt(sum(Cw.^2,2));
wpelvis = Cw ./ normwp;
%Calculo de upelvis
upelvis = cross(vpelvis, wpelvis);
%Calculo de prhip y plhip
phip_l = p15 + 0.598*A2*upelvis + 0.344*A2*vpelvis - 0.29*A2*wpelvis;
phip_r =  p15 + 0.598*A2*upelvis - 0.344*A2*vpelvis - 0.29*A2*wpelvis;

%%
%RODILLA DERECHA
%Calculo de vknee_r
Avkr = p3-p5;               %[x, y, z]
Bvkr = Avkr.^2;                %[x^2, y^2, z^2]
normvkr = sqrt(sum(Bvkr,2));  %sqrt(x^2 + y^2 + z^2)
vknee_r = Avkr ./ normvkr;
%Calculo de uknee_r
Aukr = p4 - p5;
Bukr = (p3 - p5);
Cukr = cross(Aukr, Bukr);
normukr = sqrt(sum(Cukr.^2,2));
uknee_r = Cukr ./ normukr;
%Calculo de wnkee_r
wknee_r = cross(uknee_r, vknee_r);
%Calculo de pknee_r
pknee_r = p5 + 0.000*A11*uknee_r+ 0.000*A11*vknee_r + 0.500*A11*wknee_r;

%%
%RODILLA IZQUIERDA
%Calculo de vknee_l
Avkl = p10-p12;               %[x, y, z]
Bvkl = Avkl.^2;                %[x^2, y^2, z^2]
normvkl = sqrt(sum(Bvkl,2));  %sqrt(x^2 + y^2 + z^2)
vknee_l = Avkl ./ normvkl;
%Calculo de uknee_l
Aukl = p10 - p12;
Bukl = (p11 - p12);
Cukl = cross(Aukl, Bukl);
normukl = sqrt(sum(Cukl.^2,2));
uknee_l = Cukl ./ normukl;
%Calculo de wnkee_l
wknee_l = cross(uknee_l, vknee_l);
%Calculo de pknee_l
pknee_l = p12 + 0.000*A12*uknee_l + 0.000*A12*vknee_l - 0.500*A11*wknee_l;

%%
%PIE DERECHO
%Calculo de ufoot_r
Aufr = p1-p2;               %[x, y, z]
Bufr = Aufr.^2;                %[x^2, y^2, z^2]
normufr = sqrt(sum(Bufr,2));  %sqrt(x^2 + y^2 + z^2)
ufoot_r = Aufr ./ normufr;
%Calculo de wfoot_r
Awfr = p1-p3;
Bwfr = (p2 - p3);
Cwfr = cross(Awfr, Bwfr);
normwfr = sqrt(sum(Cwfr.^2,2));
wfoot_r = Cwfr ./ normwfr;
%Calculo de vfoot_r
vfoot_r = cross(wfoot_r, ufoot_r);
%Calculo de pfoot_r y ptoe_r
pankle_r = p3 + 0.016*A13*ufoot_r + 0.392*A15*vfoot_r + 0.478*A17*wfoot_r;
ptoe_r = p3 + 0.742*A13*ufoot_r + 1.074*A15*vfoot_r - 0.187*A19*wfoot_r;

%%
%PIE IZQUIERDO
%Calculo de ufoot_l
Aufl = p8-p9;               %[x, y, z]
Bufl = Aufl.^2;                %[x^2, y^2, z^2]
normufl = sqrt(sum(Bufl,2));  %sqrt(x^2 + y^2 + z^2)
ufoot_l = Aufl ./ normufl;
%Calculo de wfoot_l
Awfl = p8 - p10;
Bwfl = (p9 - p10);
Cwfl = cross(Awfl, Bwfl);
normwfl = sqrt(sum(Cwfl.^2,2));
wfoot_l = Cwfl ./ normwfl;
%Calculo de vfoot_l
vfoot_l = cross(wfoot_l, ufoot_l);
%Calculo de pfoot_l y ptoe_l
pankle_l = p10 + 0.016*A14*ufoot_l + 0.392*A16*vfoot_l - 0.478*A18*wfoot_l;
ptoe_l = p10 + 0.742*A14*ufoot_l + 1.074*A16*vfoot_l + 0.187*A20*wfoot_l;

%%
%CENTROS DE MASA
CM_thigh_r = phip_r + 0.39*(pknee_r - phip_r);
CM_thigh_l = phip_l + 0.39*(pknee_l - phip_l);

CM_leg_r = pknee_r + 0.42*(pankle_r - pknee_r);
CM_leg_l = pknee_l + 0.42*(pankle_l - pknee_l);

CM_foot_r = p2 + 0.44*(ptoe_r - p2);
CM_foot_l = p9 + 0.44*(ptoe_l - p9);

%%
%SISTEMAS COORDENADOS
%PELVIS
i_pelvis=wpelvis;
j_pelvis=upelvis;
k_pelvis=vpelvis;

%%
%MUSLOS
Ai_thigh_r = phip_r - pknee_r;
Bi_thigh_r=Ai_thigh_r.^2;
normBi_thigh_r=sqrt(sum(Bi_thigh_r,2));
i_thigh_r=Ai_thigh_r./normBi_thigh_r;

Aj_thigh_r = p6 - phip_r;
Bj_thigh_r = pknee_r - phip_r;
Cj_thigh_r = cross(Aj_thigh_r,Bj_thigh_r);
normCj_thigh_r = sqrt(sum(Cj_thigh_r.^2,2));
j_thigh_r = Cj_thigh_r./normCj_thigh_r;

k_thigh_r = cross(i_thigh_r,j_thigh_r);

Ai_thigh_l = phip_l - pknee_l;
Bi_thigh_l=Ai_thigh_l.^2;
normBi_thigh_l=sqrt(sum(Bi_thigh_l,2));
i_thigh_l=Ai_thigh_l./normBi_thigh_l;

Aj_thigh_l = pknee_l - phip_l;
Bj_thigh_l = p13 - phip_l;
Cj_thigh_l = cross(Aj_thigh_l,Bj_thigh_l);
normCj_thigh_l = sqrt(sum(Cj_thigh_l.^2,2));
j_thigh_l = Cj_thigh_l./normCj_thigh_l;

k_thigh_l = cross(i_thigh_l,j_thigh_l);

%%
%PIERNAS
Ai_leg_r= pknee_r - pankle_r;
Bi_leg_r = Ai_leg_r.^2;
normBi_leg_r = sqrt(sum(Bi_leg_r,2));
i_leg_r = Ai_leg_r./normBi_leg_r;

Aj_leg_r = p5 - pknee_r;
Bj_leg_r = pankle_r - pknee_r;
Cj_leg_r = cross(Aj_leg_r,Bj_leg_r);
normCj_leg_r = sqrt(sum(Cj_leg_r.^2,2));
j_leg_r = Cj_leg_r./normCj_leg_r;

k_leg_r = cross(i_leg_r,j_leg_r);

Ai_leg_l = pknee_l - pankle_l;
Bi_leg_l = Ai_leg_l.^2;
normBi_leg_l = sqrt(sum(Bi_leg_l,2));
i_leg_l = Ai_leg_l./normBi_leg_l;

Aj_leg_l = pankle_l - pknee_l;
Bj_leg_l = p12 - pknee_l;
Cj_leg_l = cross(Aj_leg_l,Bj_leg_l);
normCj_leg_l = sqrt(sum(Cj_leg_l.^2,2));
j_leg_l = Cj_leg_l./normCj_leg_l;

k_leg_l = cross(i_leg_l,j_leg_l);

%%
%PIES
Ai_foot_r = p2 - ptoe_r;
Bi_foot_r = Ai_foot_r.^2;
normBi_foot_r = sqrt(sum(Bi_foot_r,2));
i_foot_r = Ai_foot_r./normBi_foot_r;

Ak_foot_r = pankle_r - p2;
Bk_foot_r = ptoe_r - p2;
Ck_foot_r = cross(Ak_foot_r,Bk_foot_r);
normCk_foot_r = sqrt(sum(Ck_foot_r.^2,2));
k_foot_r = Ck_foot_r./ normCk_foot_r;

j_foot_r = cross(k_foot_r,i_foot_r);

Ai_foot_l = p9 - ptoe_l;
Bi_foot_l = Ai_foot_l.^2;
normBi_foot_l =sqrt(sum(Bi_foot_l,2));
i_foot_l = Ai_foot_l./normBi_foot_l;

Ak_foot_l = pankle_l - p9;
Bk_foot_l = ptoe_l - p9;
Ck_foot_l = cross(Ak_foot_l,Bk_foot_l);
normCk_foot_l = sqrt(sum(Ck_foot_l.^2,2));
k_foot_l = Ck_foot_l./normCk_foot_l;

j_foot_l = cross(k_foot_l,i_foot_l);

%FIN DE LOS CALCULOS



% %%
% %%GRAFICAS
% %Marcadores  y versores u, v, w
% %CADERA
% figure;
% plot3(p7(:,1), p7(:,2), p7(:,3), 'r', 'LineWidth',2)%marcador EIAS derecha
% hold on;
% plot3(phip_r(:,1),phip_r(:,2),phip_r(:,3),'r--','LineWidth',2);%CENTRO ARTICULAR derecho de la cadera
% hold on;
% plot3(p14(:,1), p14(:,2), p14(:,3), 'b', 'LineWidth',2)%marcador EIAS izquierda
% hold on;
% plot3(phip_l(:,1),phip_l(:,2),phip_l(:,3),'b--','LineWidth',2);%CENTRO ARTICULAR izquierdo de la cadera
% hold on;
% plot3(p15(:,1), p15(:,2), p15(:,3), 'k', 'LineWidth',2)%marcador sacro
% hold on;
% for j = 1:10:length(p15)
% quiver3(p15(j,1), p15(j,2), p15(j,3),upelvis(j,1)./10,upelvis(j,2)./10,upelvis(j,3)./10,'b');
% hold on;
% quiver3(p15(j,1), p15(j,2), p15(j,3),vpelvis(j,1)./10,vpelvis(j,2)./10,vpelvis(j,3)./10,'r');
% hold on;
% quiver3(p15(j,1), p15(j,2), p15(j,3),wpelvis(j,1)./10,wpelvis(j,2)./10,wpelvis(j,3)./10,'g');
% hold on;
% end
% legend('Marcador del sacro','Marcador del ASIS derecho','Marcador el ASIS izquierdo','u de pelvis','v de pelvis','w de pelvis');
% xlabel('Eje X');
% ylabel('Eje Y');
% zlabel('Eje Z');
% 
% %RODILLAS
% %%
% %RODILLA DERECHA
% figure;
% plot3(p5(:,1), p5(:,2), p5(:,3), 'r', 'LineWidth',2)%marcador rodilla derecha (epicondilo)
% hold on;
% plot3(p3(:,1), p3(:,2), p3(:,3), 'k', 'LineWidth',2)%marcador maleolo lateral derecho
% hold on;
% plot3(pknee_r(:,1), pknee_r(:,2), pknee_r(:,3), 'k--', 'LineWidth',2)%CENTRO ARTICULAR de la rodilla derecha
% hold on;
% 
% 
% %RODILLA IZQUIERDA
% plot3(p12(:,1), p12(:,2), p12(:,3), 'r', 'LineWidth',2)%marcador rodilla izquierda (epicondilo)
% hold on;
% plot3(p10(:,1), p10(:,2), p10(:,3), 'k', 'LineWidth',2)%marcador maleolo lateral izquierdo
% hold on;
% plot3(pknee_l(:,1), pknee_l(:,2), pknee_l(:,3), 'k--', 'LineWidth',2)%CENTRO ARTICULAR de la rodilla izquierda
% hold on;
% 
% for j = 1:10:length(p5)
% quiver3(p5(j,1), p5(j,2), p5(j,3),uknee_r(j,1)./10,uknee_r(j,2)./10,uknee_r(j,3)./10,'b');%versor u de rodilla derecha
% hold on;
% quiver3(p5(j,1), p5(j,2), p5(j,3),vknee_r(j,1)./10,vknee_r(j,2)./10,vknee_r(j,3)./10,'r');%versor v de rodilla derecha
% hold on;
% quiver3(p5(j,1), p5(j,2), p5(j,3),wknee_r(j,1)./10,wknee_r(j,2)./10,wknee_r(j,3)./10,'g');%versor w de rodilla derecha
% hold on;
% quiver3(p12(j,1), p12(j,2), p12(j,3),uknee_l(j,1)./10,uknee_l(j,2)./10,uknee_l(j,3)./10,'b');%versor u de rodilla izquierda
% hold on;
% quiver3(p12(j,1), p12(j,2), p12(j,3),vknee_l(j,1)./10,vknee_l(j,2)./10,vknee_l(j,3)./10,'r');%versor v de rodilla izquierda
% hold on;
% quiver3(p12(j,1), p12(j,2), p12(j,3),wknee_l(j,1)./10,wknee_l(j,2)./10,wknee_l(j,3)./10,'g');%versor w de rodilla izquierda
% hold on;
% end
% legend('Marcador epicondilo derecho','Marcador maleolo lateral derecho','Centro articular de la rodilla derecha','Marcador epicondilo izquierdo','Marcador del maleolo lateral izquierdo','Centro articular de la rodilla izquierda');
% xlabel('Eje X');
% ylabel('Eje Y');
% zlabel('Eje Z');
% title('Trayectoria de marcadores y diagrama de u, v, w sobre los marcadores de los epicondilos de las rodillas');
% grid on;
% 
% %%
% %PIES
% %PIE DERECHO
% figure;
% plot3(p3(:,1), p3(:,2), p3(:,3), 'r', 'LineWidth',2)%marcador maleolo derecho
% hold on;
% plot3(p2(:,1), p2(:,2), p2(:,3), 'k', 'LineWidth',2)%marcador talon derecho
% hold on;
% plot3(pankle_r(:,1), pankle_r(:,2), pankle_r(:,3), 'k--', 'LineWidth',2)%CENTRO ARTICULAR del pie derecho
% hold on;
% plot3(ptoe_r(:,1),ptoe_r(:,2),ptoe_r(:,3),'m--','LineWidth',2)
% hold on;
% 
% %PIE IZQUIERDO
% plot3(p10(:,1), p10(:,2), p10(:,3), 'r', 'LineWidth',2)%marcador maleolo izquierdo
% hold on;
% plot3(p9(:,1), p9(:,2), p9(:,3), 'k', 'LineWidth',2)%marcador talon izquierdo
% hold on;
% plot3(pankle_l(:,1), pankle_l(:,2), pankle_l(:,3), 'k--', 'LineWidth',2)%CENTRO ARTICULAR del pie izquierdo
% hold on;
% plot3(ptoe_l(:,1),ptoe_l(:,2),ptoe_l(:,3),'m--','LineWidth',2)
% hold on;
% for j = 1:10:length(p5)
% quiver3(p3(j,1), p3(j,2), p3(j,3),ufoot_r(j,1)./10,ufoot_r(j,2)./10,ufoot_r(j,3)./10,'b');%versor u de pie derecho
% hold on;
% quiver3(p3(j,1), p3(j,2), p3(j,3),vfoot_r(j,1)./10,vfoot_r(j,2)./10,vfoot_r(j,3)./10,'r');%versor v de pie derecho
% hold on;
% quiver3(p3(j,1), p3(j,2), p3(j,3),wfoot_r(j,1)./10,wfoot_r(j,2)./10,wfoot_r(j,3)./10,'g');%versor w de pie derecho
% hold on;
% quiver3(p10(j,1), p10(j,2), p10(j,3),ufoot_l(j,1)./10,ufoot_l(j,2)./10,ufoot_l(j,3)./10,'b');%versor u de pie izquierdo
% hold on;
% quiver3(p10(j,1), p10(j,2), p10(j,3),vfoot_l(j,1)./10,vfoot_l(j,2)./10,vfoot_l(j,3)./10,'r');%versor v de pie izquierdo
% hold on;
% quiver3(p10(j,1), p10(j,2), p10(j,3),wfoot_l(j,1)./10,wfoot_l(j,2)./10,wfoot_l(j,3)./10,'g');%versor w de pie izquierdo
% hold on;
% end
% legend('Marcador meleolo derecho','Marcador del talon derecho','Centro articular del pie derecho','Marcador maleolo izquierdo','Marcador del talon izquierdo','Centro articular del pie izquierdo','Punta de pie derecho','Punta de pie izquierdo','u de pie derecho','v de pie derecho','w de pie derecho','u de pie izquierdo','v de pie izquierdo','w de pie izquierdo');
% xlabel('Eje x');
% ylabel('Eje y');
% zlabel('Eje z');
% title('Trayectoria de marcadores y diagrama de u, v, w sobre los marcadores de los maleolos de los tobillos');
% grid on;
% 
% %%
% %Graficas de los cetros de masa
% %LADO DERECHO
% figure;
% plot3(phip_r(:,1),phip_r(:,2),phip_r(:,3),'r','LineWidth',2);
% hold on;
% plot3(CM_thigh_r(:,1),CM_thigh_r(:,2),CM_thigh_r(:,3),'k--','LineWidth',2);
% hold on;
% plot3(pknee_r(:,1),pknee_r(:,2),pknee_r(:,3),'g','LineWidth',2);
% hold on;
% plot3(CM_leg_r(:,1),CM_leg_r(:,2),CM_leg_r(:,3),'k--','LineWidth',2);
% hold on;
% plot3(pankle_r(:,1),pankle_r(:,2),pankle_r(:,3),'b','LineWidth',2);
% hold on;
% plot3(CM_foot_r(:,1),CM_foot_r(:,2),CM_foot_r(:,3),'k--','LineWidth',2);
% hold on;
% legend('Centro articular cadera','Centro de masa del musmo','Centro articular de la rodilla','Centro de masa de la pierda','Centro articular del tobillo','Centro de masa del pie');
% xlabel('Eje x');
% ylabel('Eje y');
% zlabel('Eje z');
% title('Trayectoria de centros articulares y de masa de la pierna derecha');
% grid on;
% %%
% %LADO IZQUIERDO
% figure;
% plot3(phip_l(:,1),phip_l(:,2),phip_l(:,3),'r','LineWidth',2);
% hold on;
% plot3(CM_thigh_l(:,1),CM_thigh_l(:,2),CM_thigh_l(:,3),'k--','LineWidth',2);
% hold on;
% plot3(pknee_l(:,1),pknee_l(:,2),pknee_l(:,3),'g','LineWidth',2);
% hold on;
% plot3(CM_leg_l(:,1),CM_leg_l(:,2),CM_leg_l(:,3),'k--','LineWidth',2);
% hold on;
% plot3(pankle_l(:,1),pankle_l(:,2),pankle_l(:,3),'b','LineWidth',2);
% hold on;
% plot3(CM_foot_l(:,1),CM_foot_l(:,2),CM_foot_l(:,3),'k--','LineWidth',2);
% hold on;
% legend('Centro articular cadera','Centro de masa del musmo','Centro articular de la rodilla','Centro de masa de la pierda','Centro articular del tobillo','Centro de masa del pie');
% xlabel('Eje x');
% ylabel('Eje y');
% zlabel('Eje z');
% title('Trayectoria de centros articulares y de masa de la pierna izquierda');
% grid on;
% 
% %  Grafica de los sistemas coordenados de los segmentos de pierna y pie
% %%
% figure;
% plot3(CM_leg_r(:,1),CM_leg_r(:,2),CM_leg_r(:,3),'r','LineWidth',2);
% hold on;
% plot3(CM_leg_l(:,1),CM_leg_l(:,2),CM_leg_l(:,3),'b','LineWidth',2);
% hold on;
% for i=1:20:length(CM_leg_r)
%     quiver3(CM_leg_r(i,1),CM_leg_r(i,2),CM_leg_r(i,3),i_leg_r(i,1)./10,i_leg_r(i,2)./10,i_leg_r(i,3)./10,'r'); %versor i de pierna der
%     hold on;
%     quiver3(CM_leg_r(i,1),CM_leg_r(i,2),CM_leg_r(i,3),j_leg_r(i,1)./10,j_leg_r(i,2)./10,j_leg_r(i,3)./10,'g'); %versor j de pierna der
%     hold on;
%     quiver3(CM_leg_r(i,1),CM_leg_r(i,2),CM_leg_r(i,3),k_leg_r(i,1)./10,k_leg_r(i,2)./10,k_leg_r(i,3)./10,'b'); %versor k de pierna der
%     hold on; 
% end
% 
% for i=1:20:length(CM_leg_l)
%     quiver3(CM_leg_l(i,1),CM_leg_l(i,2),CM_leg_l(i,3),i_leg_l(i,1)./10,i_leg_l(i,2)./10,i_leg_l(i,3)./10,'r'); %versor i de pierna izq
%     hold on;
%     quiver3(CM_leg_l(i,1),CM_leg_l(i,2),CM_leg_l(i,3),j_leg_l(i,1)./10,j_leg_l(i,2)./10,j_leg_l(i,3)./10,'g'); %versor j de pierna izq
%     hold on;
%     quiver3(CM_leg_l(i,1),CM_leg_l(i,2),CM_leg_l(i,3),k_leg_l(i,1)./10,k_leg_l(i,2)./10,k_leg_l(i,3)./10,'b'); %versor k de pierna izq
%     hold on; 
% end
% 
% plot3(CM_foot_r(:,1),CM_foot_r(:,2),CM_foot_r(:,3),'r','LineWidth',2);
% hold on;
% plot3(CM_foot_l(:,1),CM_foot_l(:,2),CM_foot_l(:,3),'b','LineWidth',2);
% hold on;
% 
% for i=1:20:length(CM_foot_r)
%     quiver3(CM_foot_r(i,1),CM_foot_r(i,2),CM_foot_r(i,3),i_foot_r(i,1)./10,i_foot_r(i,2)./10,i_foot_r(i,3)./10,'r'); %versor i de pie der
%     hold on;
%     quiver3(CM_foot_r(i,1),CM_foot_r(i,2),CM_foot_r(i,3),j_foot_r(i,1)./10,j_foot_r(i,2)./10,j_foot_r(i,3)./10,'g'); %versor j de pie der
%     hold on;
%     quiver3(CM_foot_r(i,1),CM_foot_r(i,2),CM_foot_r(i,3),k_foot_r(i,1)./10,k_foot_r(i,2)./10,k_foot_r(i,3)./10,'b'); %versor k de pie der
%     hold on; 
% end
% 
% for i=1:20:length(CM_foot_l)
%     quiver3(CM_foot_l(i,1),CM_foot_l(i,2),CM_foot_l(i,3),i_foot_l(i,1)./10,i_foot_l(i,2)./10,i_foot_l(i,3)./10,'r'); %versor i de pie izq
%     hold on;
%     quiver3(CM_foot_l(i,1),CM_foot_l(i,2),CM_foot_l(i,3),j_foot_l(i,1)./10,j_foot_l(i,2)./10,j_foot_l(i,3)./10,'g'); %versor j de pie izq
%     hold on;
%     quiver3(CM_foot_l(i,1),CM_foot_l(i,2),CM_foot_l(i,3),k_foot_l(i,1)./10,k_foot_l(i,2)./10,k_foot_l(i,3)./10,'b'); %versor k de pie izq
%     hold on; 
% end
% 
% xlabel('Eje x');
% ylabel('Eje y');
% zlabel('Eje z');
% title('Trayectoria de los ejes coordenades de la pierna y pie, y centros de masa');
% grid on;
% 
% 
% % Grafica de todos los i, j y k y centros de masa
% 
% figure;
% plot3(CM_thigh_r(:,1),CM_thigh_r(:,2),CM_thigh_r(:,3),'k--','LineWidth',2);
% hold on;
% plot3(CM_leg_r(:,1),CM_leg_r(:,2),CM_leg_r(:,3),'k--','LineWidth',2);
% hold on;
% plot3(CM_foot_r(:,1),CM_foot_r(:,2),CM_foot_r(:,3),'k--','LineWidth',2);
% hold on;
% 
% plot3(p15(:,1),p15(:,2),p15(:,3),'k','LineWidth',2);
% hold on;
% plot3(CM_thigh_r(:,1),CM_thigh_r(:,2),CM_thigh_r(:,3),'b','LineWidth',2);
% hold on;
% plot3(CM_thigh_l(:,1),CM_thigh_l(:,2),CM_thigh_l(:,3),'r','LineWidth',2);
% hold on;
% 
% for i=1:20:length(p15)
%     quiver3(p15(i,1),p15(i,2),p15(i,3),i_pelvis(i,1)./10,i_pelvis(i,2)./10,i_pelvis(i,3)./10,'r'); %versor i de cadera
%     hold on;
%     quiver3(p15(i,1),p15(i,2),p15(i,3),j_pelvis(i,1)./10,j_pelvis(i,2)./10,j_pelvis(i,3)./10,'g'); %versor j de cadera
%     hold on;
%     quiver3(p15(i,1),p15(i,2),p15(i,3),k_pelvis(i,1)./10,k_pelvis(i,2)./10,k_pelvis(i,3)./10,'b'); %versor k de cadera
%     hold on; 
% end
% 
% for i=1:20:length(CM_thigh_r)
%     quiver3(CM_thigh_r(i,1),CM_thigh_r(i,2),CM_thigh_r(i,3),i_thigh_r(i,1)./10,i_thigh_r(i,2)./10,i_thigh_r(i,3)./10,'r'); %versor i de muslo derecho
%     hold on;
%     quiver3(CM_thigh_r(i,1),CM_thigh_r(i,2),CM_thigh_r(i,3),j_thigh_r(i,1)./10,j_thigh_r(i,2)./10,j_thigh_r(i,3)./10,'g'); %versor j de muslo derecho
%     hold on;
%     quiver3(CM_thigh_r(i,1),CM_thigh_r(i,2),CM_thigh_r(i,3),k_thigh_r(i,1)./10,k_thigh_r(i,2)./10,k_thigh_r(i,3)./10,'b'); %versor k de muslo derecho
%     hold on; 
% end
% 
% for i=1:20:length(CM_thigh_l)
%     quiver3(CM_thigh_l(i,1),CM_thigh_l(i,2),CM_thigh_l(i,3),i_thigh_l(i,1)./10,i_thigh_l(i,2)./10,i_thigh_l(i,3)./10,'r'); %versor i de muslo izquierdo
%     hold on;
%     quiver3(CM_thigh_l(i,1),CM_thigh_l(i,2),CM_thigh_l(i,3),j_thigh_l(i,1)./10,j_thigh_l(i,2)./10,j_thigh_l(i,3)./10,'g'); %versor j de muslo izquierdo
%     hold on;
%     quiver3(CM_thigh_l(i,1),CM_thigh_l(i,2),CM_thigh_l(i,3),k_thigh_l(i,1)./10,k_thigh_l(i,2)./10,k_thigh_l(i,3)./10,'b'); %versor k de muslo izquierdo
%     hold on; 
% end
% 
% plot3(CM_leg_r(:,1),CM_leg_r(:,2),CM_leg_r(:,3),'r','LineWidth',2);
% hold on;
% plot3(CM_leg_l(:,1),CM_leg_l(:,2),CM_leg_l(:,3),'b','LineWidth',2);
% hold on;
% for i=1:20:length(CM_leg_r)
%     quiver3(CM_leg_r(i,1),CM_leg_r(i,2),CM_leg_r(i,3),i_leg_r(i,1)./10,i_leg_r(i,2)./10,i_leg_r(i,3)./10,'r'); %versor i de pierna der
%     hold on;
%     quiver3(CM_leg_r(i,1),CM_leg_r(i,2),CM_leg_r(i,3),j_leg_r(i,1)./10,j_leg_r(i,2)./10,j_leg_r(i,3)./10,'g'); %versor j de pierna der
%     hold on;
%     quiver3(CM_leg_r(i,1),CM_leg_r(i,2),CM_leg_r(i,3),k_leg_r(i,1)./10,k_leg_r(i,2)./10,k_leg_r(i,3)./10,'b'); %versor k de pierna der
%     hold on; 
% end
% 
% for i=1:20:length(CM_leg_l)
%     quiver3(CM_leg_l(i,1),CM_leg_l(i,2),CM_leg_l(i,3),i_leg_l(i,1)./10,i_leg_l(i,2)./10,i_leg_l(i,3)./10,'r'); %versor i de pierna izq
%     hold on;
%     quiver3(CM_leg_l(i,1),CM_leg_l(i,2),CM_leg_l(i,3),j_leg_l(i,1)./10,j_leg_l(i,2)./10,j_leg_l(i,3)./10,'g'); %versor j de pierna izq
%     hold on;
%     quiver3(CM_leg_l(i,1),CM_leg_l(i,2),CM_leg_l(i,3),k_leg_l(i,1)./10,k_leg_l(i,2)./10,k_leg_l(i,3)./10,'b'); %versor k de pierna izq
%     hold on; 
% end
% 
% plot3(CM_foot_r(:,1),CM_foot_r(:,2),CM_foot_r(:,3),'r','LineWidth',2);
% hold on;
% plot3(CM_foot_l(:,1),CM_foot_l(:,2),CM_foot_l(:,3),'b','LineWidth',2);
% hold on;
% 
% for i=1:20:length(CM_foot_r)
%     quiver3(CM_foot_r(i,1),CM_foot_r(i,2),CM_foot_r(i,3),i_foot_r(i,1)./10,i_foot_r(i,2)./10,i_foot_r(i,3)./10,'r'); %versor i de pie der
%     hold on;
%     quiver3(CM_foot_r(i,1),CM_foot_r(i,2),CM_foot_r(i,3),j_foot_r(i,1)./10,j_foot_r(i,2)./10,j_foot_r(i,3)./10,'g'); %versor j de pie der
%     hold on;
%     quiver3(CM_foot_r(i,1),CM_foot_r(i,2),CM_foot_r(i,3),k_foot_r(i,1)./10,k_foot_r(i,2)./10,k_foot_r(i,3)./10,'b'); %versor k de pie der
%     hold on; 
% end
% 
% for i=1:20:length(CM_foot_l)
%     quiver3(CM_foot_l(i,1),CM_foot_l(i,2),CM_foot_l(i,3),i_foot_l(i,1)./10,i_foot_l(i,2)./10,i_foot_l(i,3)./10,'r'); %versor i de pie izq
%     hold on;
%     quiver3(CM_foot_l(i,1),CM_foot_l(i,2),CM_foot_l(i,3),j_foot_l(i,1)./10,j_foot_l(i,2)./10,j_foot_l(i,3)./10,'g'); %versor j de pie izq
%     hold on;
%     quiver3(CM_foot_l(i,1),CM_foot_l(i,2),CM_foot_l(i,3),k_foot_l(i,1)./10,k_foot_l(i,2)./10,k_foot_l(i,3)./10,'b'); %versor k de pie izq
%     hold on; 
% end
% 
% xlabel('Eje x');
% ylabel('Eje y');
% zlabel('Eje z');
% legend('1','2','3','4','5','6','i','j','k');
% title('Grafica de todos los i, j y k y centros de masa');
% grid on;

%%
%Angulos articulares

%CADERA DERECHA
A_cad_der = cross(k_pelvis,i_thigh_r);
B_cad_der = sqrt(sum(A_cad_der.^2,2));
Ijoint_hip_r = A_cad_der ./ B_cad_der;

c_cad_der = dot(Ijoint_hip_r, i_pelvis, 2);
d_cad_der = dot(k_pelvis,  i_thigh_r, 2);
e_cad_der = dot(Ijoint_hip_r, k_thigh_r, 2);

alfa_hip_r = asind(c_cad_der);%alfa flexion +, extension -
beta_hip_r = asind(d_cad_der);%beta abduccion +, aduccion -
gamma_hip_r = -asind(e_cad_der);%gamma rotacion interna +, rotacion externa -

%CADERA IZQUIERDA
A_cad_izq = cross(k_pelvis,i_thigh_l);
B_cad_izq = sqrt(sum(A_cad_izq.^2,2));
Ijoint_hip_l = A_cad_izq ./ B_cad_izq;

c_cad_izq = dot(Ijoint_hip_l, i_pelvis, 2);
d_cad_izq = dot(k_pelvis,  i_thigh_l, 2);
e_cad_izq = dot(Ijoint_hip_l, k_thigh_l, 2);

alfa_hip_l = asind(c_cad_izq);%alfa flexion +, extension -
beta_hip_l = -asind(d_cad_izq);%beta abduccion +, aduccion -
gamma_hip_l = asind(e_cad_izq);%gamma rotacion interna +, rotacion externa -

%RODILLA DERECHA
A_rod_der = cross(k_thigh_r, i_leg_r);
B_rod_der = sqrt(sum(A_rod_der.^2,2));
Ijoint_knee_r = A_rod_der ./ B_rod_der;

c_rod_der = dot(Ijoint_knee_r,i_thigh_r,2);
d_rod_der = dot(k_thigh_r,i_leg_r,2);
e_rod_der = dot(Ijoint_knee_r,k_leg_r,2);

alfa_knee_r = -asind(c_rod_der);
beta_knee_r = asind(d_rod_der);
gamma_knee_r = -asind(e_rod_der);

%RODILLA IZQUIERDA
A_rod_izq = cross(k_thigh_l, i_leg_l);
B_rod_izq = sqrt(sum(A_rod_izq.^2,2));
Ijoint_knee_l = A_rod_izq ./ B_rod_izq;

c_rod_izq = dot(Ijoint_knee_l,i_thigh_l,2);
d_rod_izq = dot(k_thigh_l,i_leg_l,2);
e_rod_izq = dot(Ijoint_knee_l,k_leg_l,2);

alfa_knee_l = -asind(c_rod_izq);
beta_knee_l = -asind(d_rod_izq);
gamma_knee_l = asind(e_rod_izq);

%TOBILLO DERECHO
A_tob_der = cross(k_leg_r,i_foot_r);
B_tob_der = sqrt(sum(A_tob_der.^2,2));
Ijoint_ankle_r = A_tob_der ./ B_tob_der;

c_tob_der = dot(Ijoint_ankle_r,j_leg_r,2);
d_tob_der = dot(k_thigh_r,i_foot_r,2);
e_tob_der = dot(Ijoint_ankle_r,k_foot_r,2);

alfa_ankle_r = -asind(c_tob_der);
beta_ankle_r = asind(d_tob_der);
gamma_ankle_r = asind(e_tob_der);

%TOBILLO IZQUIERDO
A_tob_izq = cross(k_leg_l,i_foot_l);
B_tob_izq = sqrt(sum(A_tob_izq.^2,2));
Ijoint_ankle_l = A_tob_izq ./ B_tob_izq;

c_tob_izq = dot(Ijoint_ankle_l,j_leg_l,2);
d_tob_izq = dot(k_thigh_l,i_foot_l,2);
e_tob_izq = dot(Ijoint_ankle_l,k_foot_l,2);

alfa_ankle_l = -asind(c_tob_izq);
beta_ankle_l = -asind(d_tob_izq);
gamma_ankle_l = -asind(e_tob_izq);




%%
%RECORTE Y DESPLAZAMIENTO
%CADERA DERECHA
alfa_hip_r = alfa_hip_r(RHS1-inicio:RHS2-inicio);
[Alfa_hip_r] = InterpolaA100Muestras(alfa_hip_r);

beta_hip_r = beta_hip_r(RHS1-inicio:RHS2-inicio);
[Beta_hip_r] = InterpolaA100Muestras(beta_hip_r);

gamma_hip_r = gamma_hip_r(RHS1-inicio:RHS2-inicio);
[Gamma_hip_r] = InterpolaA100Muestras(gamma_hip_r);

%CADERA IZQUIERDA
alfa_hip_l = alfa_hip_l(1:LHS2-inicio);
[Alfa_hip_l] = InterpolaA100Muestras(alfa_hip_l);

beta_hip_l = beta_hip_l(1:LHS2-inicio);
[Beta_hip_l] = InterpolaA100Muestras(beta_hip_l);

gamma_hip_l = gamma_hip_l(1:LHS2-inicio);
[Gamma_hip_l] = InterpolaA100Muestras(gamma_hip_l);

%RODILLA DERECHA
alfa_knee_r = alfa_knee_r(RHS1-inicio:RHS2-inicio);
[Alfa_knee_r] = InterpolaA100Muestras(alfa_knee_r);

beta_knee_r = beta_knee_r(RHS1-inicio:RHS2-inicio);
[Beta_knee_r] = InterpolaA100Muestras(beta_knee_r);

gamma_knee_r = gamma_knee_r(RHS1-inicio:RHS2-inicio);
[Gamma_knee_r] = InterpolaA100Muestras(gamma_knee_r);

%RODILLA IZQUIERDA
alfa_knee_l = alfa_knee_l(1:LHS2-inicio);
[Alfa_knee_l] = InterpolaA100Muestras(alfa_knee_l);

beta_knee_l = beta_knee_l(1:LHS2-inicio);
[Beta_knee_l] = InterpolaA100Muestras(beta_knee_l);

gamma_knee_l = gamma_knee_l(1:LHS2-inicio);
[Gamma_knee_l] = InterpolaA100Muestras(gamma_knee_l);

%TOBILLO DERECHO
alfa_ankle_r = alfa_ankle_r(RHS1-inicio:RHS2-inicio);
[Alfa_ankle_r] = InterpolaA100Muestras(alfa_ankle_r);

beta_ankle_r = beta_ankle_r(RHS1-inicio:RHS2-inicio);
[Beta_ankle_r] = InterpolaA100Muestras(beta_ankle_r);

gamma_ankle_r = gamma_ankle_r(RHS1-inicio:RHS2-inicio);
[Gamma_ankle_r] = InterpolaA100Muestras(gamma_ankle_r);

%TOBILLO IZQUIERDO
alfa_ankle_l = alfa_ankle_l(1:LHS2-inicio);
[Alfa_ankle_l] = InterpolaA100Muestras(alfa_ankle_l);

beta_ankle_l = beta_ankle_l(1:LHS2-inicio);
[Beta_ankle_l] = InterpolaA100Muestras(beta_ankle_l);

gamma_ankle_l = gamma_ankle_l(1:LHS2-inicio);
[Gamma_ankle_l] = InterpolaA100Muestras(gamma_ankle_l);

% %%
% %GRAFICAS DE LOS ANGULOS
% %CADERA
% figure;
% subplot(3,3,1);
% plot(Alfa_hip_r,'r');
% hold on;
% plot(Alfa_hip_l);
% title('Angulo de flexion(+) y extension(-) de cadera');
% ylabel('Grados');
% xlabel('% del CM');
% grid on;
% 
% subplot(3,3,2);
% plot(Beta_hip_r,'r');
% hold on;
% plot(Beta_hip_l);
% title('Angulo de abduccion(+) y aduccion(-) de cadera');
% ylabel('Grados');
% xlabel('% del CM');
% grid on;
% 
% subplot(3,3,3);
% plot(Gamma_hip_r,'r');
% hold on;
% plot(Gamma_hip_l);
% title('Angulo de rotacion int(+) y ext(-) de cadera');
% ylabel('Grados');
% xlabel('% del CM');
% grid on;
% 
% %RODILLAS
% subplot(3,3,4);
% plot(Alfa_knee_r,'r');
% hold on;
% plot(Alfa_knee_l);
% title('Angulo de flexion(+) y extension(-) de rodillas');
% ylabel('Grados');
% xlabel('% del CM');
% grid on;
% 
% subplot(3,3,5);
% plot(Beta_knee_r,'r');
% hold on;
% plot(Beta_knee_l);
% title('Angulo de abduccion(+) y aduccion(-) de rodillas');
% ylabel('Grados');
% xlabel('% del CM');
% grid on;
% 
% subplot(3,3,6);
% plot(Gamma_knee_r,'r');
% hold on;
% plot(Gamma_knee_l);
% title('Angulo de rotacion int(+) y ext(-) de rodillas');
% ylabel('Grados');
% xlabel('% del CM');
% grid on;
% 
% %TOBILLOS
% subplot(3,3,7);
% plot(Alfa_ankle_r,'r');
% hold on;
% plot(Alfa_ankle_l);
% title('Angulo de flexion(+) y extension(-) de tobillos');
% ylabel('Grados');
% xlabel('% del CM');
% grid on;
% 
% subplot(3,3,8);
% plot(Beta_ankle_r,'r');
% hold on;
% plot(Beta_ankle_l);
% title('Angulo de abduccion(+) y aduccion(-) de tobillos');
% ylabel('Grados');
% xlabel('% del CM');
% grid on;
% 
% subplot(3,3,9);
% plot(Gamma_ankle_r,'r');
% hold on;
% plot(Gamma_ankle_l);
% title('Angulo de rotacion int(+) y ext(-) de tobillos');
% ylabel('Grados');
% xlabel('% del CM');
% grid on;

%% Angulos de euler
I = zeros(size(i_pelvis));
I(:,1)=1;

J = zeros(size(j_pelvis));
J(:,2)=1;

K = zeros(size(k_pelvis));
K(:,3)=1;
%% Angulos de euler - Pelvis
[alfa_sen_pelvis,alfa_cos_pelvis,beta_sen_pelvis,beta_cos_pelvis,gamma_sen_pelvis,gamma_cos_pelvis]= anguloeuler(i_pelvis,j_pelvis,k_pelvis);

alfa_pelvis = alfa_sen_pelvis;
beta_pelvis = beta_cos_pelvis;
gamma_pelvis = gamma_sen_pelvis;

[d_alfa_pelvis,d_beta_pelvis,d_gamma_pelvis] = derivadas(alfa_pelvis,beta_pelvis,gamma_pelvis,fm);

%[w_pelvis_x,w_pelvis_y,w_pelvis_z] = velocidadangularsegmento(alfa_pelvis,d_alfa_pelvis,beta_pelvis,d_beta_pelvis,gamma_pelvis,d_gamma_pelvis);

%% Angulos de euler - Muslo derecho
[alfa_sen_thigh_r,alfa_cos_thigh_r,beta_sen_thigh_r,beta_cos_thigh_r,gamma_sen_thigh_r,gamma_cos_thigh_r]= anguloeuler(i_thigh_r,j_thigh_r,k_thigh_r);

alfa_thigh_r = alfa_sen_thigh_r;
beta_thigh_r = beta_cos_thigh_r;
gamma_thigh_r = gamma_cos_thigh_r;

[d_alfa_thigh_r,d_beta_thigh_r,d_gamma_thigh_r] = derivadas(alfa_thigh_r,beta_thigh_r,gamma_thigh_r,fm);
%% Angulos de euler - Muslo izquierdo
[alfa_sen_thigh_l,alfa_cos_thigh_l,beta_sen_thigh_l,beta_cos_thigh_l,gamma_sen_thigh_l,gamma_cos_thigh_l]= anguloeuler(i_thigh_l,j_thigh_l,k_thigh_l);

alfa_thigh_l = alfa_sen_thigh_l;
beta_thigh_l = beta_cos_thigh_l;
gamma_thigh_l = gamma_cos_thigh_l;

[d_alfa_thigh_l,d_beta_thigh_l,d_gamma_thigh_l] = derivadas(alfa_thigh_l,beta_thigh_l,gamma_thigh_l,fm);
%% Angulos de euler - Pierna derecha
[alfa_sen_leg_r,alfa_cos_leg_r,beta_sen_leg_r,beta_cos_leg_r,gamma_sen_leg_r,gamma_cos_leg_r]= anguloeuler(i_leg_r,j_leg_r,k_leg_r);

alfa_leg_r = alfa_sen_leg_r;
beta_leg_r = beta_cos_leg_r;
gamma_leg_r = gamma_cos_leg_r;

[d_alfa_leg_r,d_beta_leg_r,d_gamma_leg_r] = derivadas(alfa_leg_r,beta_leg_r,gamma_leg_r,fm);
%% Angulos de euler - Pierna izquierda
[alfa_sen_leg_l,alfa_cos_leg_l,beta_sen_leg_l,beta_cos_leg_l,gamma_sen_leg_l,gamma_cos_leg_l]= anguloeuler(i_leg_l,j_leg_l,k_leg_l);

alfa_leg_l = alfa_sen_leg_l;
beta_leg_l = beta_cos_leg_l;
gamma_leg_l = gamma_cos_leg_l;

[d_alfa_leg_l,d_beta_leg_l,d_gamma_leg_l] = derivadas(alfa_leg_l,beta_leg_l,gamma_leg_l,fm);
%% Angulos de euler - pie derecho
[alfa_sen_foot_r,alfa_cos_foot_r,beta_sen_foot_r,beta_cos_foot_r,gamma_sen_foot_r,gamma_cos_foot_r]= anguloeuler(i_foot_r,j_foot_r,k_foot_r);

alfa_foot_r = alfa_sen_foot_r;
beta_foot_r = beta_cos_foot_r;
gamma_foot_r = gamma_sen_foot_r;

[d_alfa_foot_r,d_beta_foot_r,d_gamma_foot_r] = derivadas(alfa_foot_r,beta_foot_r,gamma_foot_r,fm);
%% Angulos de euler - pie izquierdo
[alfa_sen_foot_l,alfa_cos_foot_l,beta_sen_foot_l,beta_cos_foot_l,gamma_sen_foot_l,gamma_cos_foot_l]= anguloeuler(i_foot_l,j_foot_l,k_foot_l);

alfa_foot_l = alfa_sen_foot_l;
beta_foot_l = beta_cos_foot_l;
gamma_foot_l = gamma_sen_foot_l;

[d_alfa_foot_l,d_beta_foot_l,d_gamma_foot_l] = derivadas(alfa_foot_l,beta_foot_l,gamma_foot_l,fm);

% 
% graficacion de ang de euler
% Reviso ángulos de euler para ver que no hayan saltos
% En el caso de usar el arco seno, los saltos estarán carca de los 90°
% En el caso de usar el arco coseno, los satlos estarán cerca de los 180°
% 
% %
% pelvis
% figure;
% subplot(3,1,1);
% plot(alfa_pelvis,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo alfa de pelvis');
% grid on;
% 
% subplot(3,1,2);
% plot(beta_pelvis,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo beta de pelvis');
% grid on;
% 
% subplot(3,1,3);
% plot(gamma_pelvis,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo gamma de pelvis');
% grid on;
% 
% %
% muslos
% figure;
% subplot(3,2,1);
% plot(alfa_thigh_r,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo alfa de muslo derecho');
% grid on;
% 
% subplot(3,2,3);
% plot(beta_thigh_r,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo beta de muslo derecho');
% grid on;
% 
% subplot(3,2,5);
% plot(gamma_thigh_r,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo gamma de muslo derecho');
% grid on;
% 
% subplot(3,2,2);
% plot(alfa_thigh_l,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo alfa de muslo izquierdo');
% grid on;
% 
% subplot(3,2,4);
% plot(beta_thigh_l,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo beta de muslo izquierdo');
% grid on;
% 
% subplot(3,2,6);
% plot(gamma_thigh_l,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo gamma de muslo izquierdo');
% grid on;
% %
% piernas
% figure;
% subplot(3,2,1);
% plot(alfa_leg_r,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo alfa de pierna derecha');
% grid on;
% 
% subplot(3,2,3);
% plot(beta_leg_r,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo beta de pierna derecha');
% grid on;
% 
% subplot(3,2,5);
% plot(gamma_leg_r,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo gamma de pierna derecha');
% grid on;
% 
% subplot(3,2,2);
% plot(alfa_leg_l,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo alfa de pierna izquierda');
% grid on;
% 
% subplot(3,2,4);
% plot(beta_leg_l,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo beta de pierna izquierda');
% grid on;
% 
% subplot(3,2,6);
% plot(gamma_leg_l,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo gamma de pierna izquierda');
% grid on;
% 
% %
% pies
% figure;
% subplot(3,2,1);
% plot(alfa_foot_r,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo alfa de pie derecho');
% grid on;
% 
% subplot(3,2,3);
% plot(beta_foot_r,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo beta de pie derecho');
% grid on;
% 
% subplot(3,2,5);
% plot(gamma_foot_r,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo gamma de pie derecho');
% grid on;
% 
% subplot(3,2,2);
% plot(alfa_foot_l,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo alfa de pie izquierdo');
% grid on;
% 
% subplot(3,2,4);
% plot(beta_foot_l,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo beta de pie izquierdo');
% grid on;
% 
% subplot(3,2,6);
% plot(gamma_foot_l,'LineWidth',2);
% xlabel('Frames');
% ylabel('Grados');
% title('Angulo gamma de pie izquierdo');
% grid on;

%% velocidades angulares
% Pelvis
[w_pelvis_x, w_pelvis_y, w_pelvis_z] = velocidadangularsegmento(alfa_pelvis, d_alfa_pelvis, beta_pelvis, d_beta_pelvis, gamma_pelvis, d_gamma_pelvis);

% Muslo derecho
[w_thigh_r_x, w_thigh_r_y, w_thigh_r_z] = velocidadangularsegmento(alfa_thigh_r, d_alfa_thigh_r, beta_thigh_r, d_beta_thigh_r, gamma_thigh_r, d_gamma_thigh_r);

% Muslo izquierdo
[w_thigh_l_x, w_thigh_l_y, w_thigh_l_z] = velocidadangularsegmento(alfa_thigh_l, d_alfa_thigh_l, beta_thigh_l, d_beta_thigh_l, gamma_thigh_l, d_gamma_thigh_l);

% Pierna derecha
[w_leg_r_x, w_leg_r_y, w_leg_r_z] = velocidadangularsegmento(alfa_leg_r, d_alfa_leg_r, beta_leg_r, d_beta_leg_r, gamma_leg_r, d_gamma_leg_r);

% Pierna izquierda
[w_leg_l_x, w_leg_l_y, w_leg_l_z] = velocidadangularsegmento(alfa_leg_l, d_alfa_leg_l, beta_leg_l, d_beta_leg_l, gamma_leg_l, d_gamma_leg_l);

% Pie derecho
[w_foot_r_x, w_foot_r_y, w_foot_r_z] = velocidadangularsegmento(alfa_foot_r, d_alfa_foot_r, beta_foot_r, d_beta_foot_r, gamma_foot_r, d_gamma_foot_r);

% Pie izquierdo
[w_foot_l_x, w_foot_l_y, w_foot_l_z] = velocidadangularsegmento(alfa_foot_l, d_alfa_foot_l, beta_foot_l, d_beta_foot_l, gamma_foot_l, d_gamma_foot_l);

%% Recorte e interpolacion de las diferentes velocidades angulares w

%%
%pelvis
w_pelvis_aux = [w_pelvis_x w_pelvis_y w_pelvis_z];

w_pelvis = w_pelvis_aux(RHS1-inicio:RHS2-inicio,:);

w0x = InterpolaA100Muestras(w_pelvis(:,1));
w0y = InterpolaA100Muestras(w_pelvis(:,2));
w0z = InterpolaA100Muestras(w_pelvis(:,3));

%%
%muslo derecho
w_thigh_r_aux = [w_thigh_r_x w_thigh_r_y w_thigh_r_z];

w_thigh_r = w_thigh_r_aux(RHS1-inicio:RHS2-inicio,:);

w1x = InterpolaA100Muestras(w_thigh_r(:,1));
w1y = InterpolaA100Muestras(w_thigh_r(:,2));
w1z = InterpolaA100Muestras(w_thigh_r(:,3));
%%
%muslo izquierdo
w_thigh_l_aux = [w_thigh_l_x w_thigh_l_y w_thigh_l_z];

w_thigh_l = w_thigh_l_aux(1:LHS2-inicio,:);

w2x = InterpolaA100Muestras(w_thigh_l(:,1));
w2y = InterpolaA100Muestras(w_thigh_l(:,2));
w2z = InterpolaA100Muestras(w_thigh_l(:,3));
%%
%pierna derecha
w_leg_r_aux = [w_leg_r_x w_leg_r_y w_leg_r_z];

w_leg_r = w_leg_r_aux(RHS1-inicio:RHS2-inicio,:);

w3x = InterpolaA100Muestras(w_leg_r(:,1));
w3y = InterpolaA100Muestras(w_leg_r(:,2));
w3z = InterpolaA100Muestras(w_leg_r(:,3));
%%
%pierna izquierda
w_leg_l_aux = [w_leg_l_x w_leg_l_y w_leg_l_z];

w_leg_l = w_leg_l_aux(1:LHS2-inicio,:);

w4x = InterpolaA100Muestras(w_leg_l(:,1));
w4y = InterpolaA100Muestras(w_leg_l(:,2));
w4z = InterpolaA100Muestras(w_leg_l(:,3));
%%
%pie derecho
w_foot_r_aux = [w_foot_r_x w_foot_r_y w_foot_r_z];

w_foot_r = w_foot_r_aux(RHS1-inicio:RHS2-inicio,:);

w5x = InterpolaA100Muestras(w_foot_r(:,1));
w5y = InterpolaA100Muestras(w_foot_r(:,2));
w5z = InterpolaA100Muestras(w_foot_r(:,3));
%%
%pie izquierdo
w_foot_l_aux = [w_foot_l_x w_foot_l_y w_foot_l_z];

w_foot_l = w_foot_l_aux(1:LHS2-inicio,:);

w6x = InterpolaA100Muestras(w_foot_l(:,1));
w6y = InterpolaA100Muestras(w_foot_l(:,2));
w6z = InterpolaA100Muestras(w_foot_l(:,3));

% %% GRAFICA DE VELOCIDADES ANGULARES
% %ROJO - DERECHO
% %VERDE -IZQUIERDO
% %%
% %PELVIS
% % figure;
% % subplot(3,1,1);
% % plot(w0x,'b','LineWidth',2);
% % title('Vel. angular de pelvis en x local');
% % ylabel('Grados /seg');
% % grid on;
% % 
% % subplot(3,1,2);
% % plot(w0y,'b','LineWidth',2);
% % title('Vel. angular de pelvis en y local');
% % ylabel('Grados /seg');
% % grid on;
% % 
% % subplot(3,1,3);
% % plot(w0z,'b','LineWidth',2);
% % title('Vel. angular de pelvis en z local');
% % ylabel('Grados /seg');
% % grid on;
% %%
% figure;
% %MUSLOS
% subplot(3,3,1);
% plot(w1x,'r','LineWidth',2);
% hold on;
% plot(w2x,'g','LineWidth',2);
% title('Vel. angular de los muslos en x local');
% ylabel('Grados /seg');
% grid on;
% 
% subplot(3,3,2);
% plot(w1y,'r','LineWidth',2);
% hold on;
% plot(w2y,'g','LineWidth',2);
% title('Vel. angular de los muslos en y local');
% ylabel('Grados /seg');
% grid on;
% 
% subplot(3,3,3);
% plot(w1z,'r','LineWidth',2);
% hold on;
% plot(w2z,'g','LineWidth',2);
% title('Vel. angular de los muslos en z local');
% ylabel('Grados /seg');
% grid on;
% 
% %%
% %PIERNAS
% subplot(3,3,4);
% plot(w3x,'r','LineWidth',2);
% hold on;
% plot(w4x,'g','LineWidth',2);
% title('Vel. angular de las piernas en x local');
% ylabel('Grados /seg');
% grid on;
% 
% subplot(3,3,5);
% plot(w3y,'r','LineWidth',2);
% hold on;
% plot(w4y,'g','LineWidth',2);
% title('Vel. angular de las piernas en y local');
% ylabel('Grados /seg');
% grid on;
% 
% subplot(3,3,6);
% plot(w3z,'r','LineWidth',2);
% hold on;
% plot(w4z,'g','LineWidth',2);
% title('Vel. angular de las piernas en z local');
% ylabel('Grados /seg');
% grid on;
% 
% %%
% %PIES
% subplot(3,3,7);
% plot(w5x,'r','LineWidth',2);
% hold on;
% plot(w6x,'g','LineWidth',2);
% title('Vel. angular de los pies en x local');
% ylabel('Grados /seg');
% grid on;
% 
% subplot(3,3,8);
% plot(w5y,'r','LineWidth',2);
% hold on;
% plot(w6y,'g','LineWidth',2);
% title('Vel. angular de los pies en y local');
% ylabel('Grados /seg');
% grid on;
% 
% subplot(3,3,9);
% plot(w5z,'r','LineWidth',2);
% hold on;
% plot(w6z,'g','LineWidth',2);
% title('Vel. angular de los piez en z local');
% ylabel('Grados /seg');
% grid on;
%% Conversión de rad/s a m/s

%% Calculo de la masa de cada segmento

%y = b0 + b1x1 + b2x2, donde x1 es la masa en kg
%y x2 es la altura en m. Entonces y me da en kg
%Dado que la masa de los segmentos la estimamos a partir de la altura y
%el peso, los segmentos ipsilaterales serán estimados como de igual masa.
%Los b están en el apunte

M_foot = -0.829 + 0.0077*A1 + 0.0073*altura*100;
M_leg = -1.592 + 0.0362*A1 + 0.0121*altura*100;
M_thigh = -2.649 + 0.1463*A1 + 0.0137*altura*100;

%El sujeto mide 179.5 cm y pesa 92.5 kg.
%Cada muslo 13.3kg, cada pierna 3.9 kg, cada pie 1.2 Kg
%Los valores están dentro de valores esperados
%el muslo representa la mayor parte del miembro inferior, mientras que la
%% Calculo de la lineal de los segmentos
v_thigh_r = zeros(size(CM_thigh_r));
v_thigh_l = zeros(size(CM_thigh_l));

v_leg_r = zeros(size(CM_leg_r));
v_leg_l = zeros(size(CM_leg_l));

v_foot_r = zeros(size(CM_foot_r));
v_foot_l = zeros(size(CM_foot_l));

[v_thigh_r(:,1),v_thigh_r(:,2),v_thigh_r(:,3)] = derivadas(CM_thigh_r(:,1),CM_thigh_r(:,2),CM_thigh_r(:,3),fm);
[v_thigh_l(:,1),v_thigh_l(:,2),v_thigh_l(:,3)] = derivadas(CM_thigh_l(:,1),CM_thigh_l(:,2),CM_thigh_l(:,3),fm);

[v_leg_r(:,1),v_leg_r(:,2),v_leg_r(:,3)] = derivadas(CM_leg_r(:,1),CM_leg_r(:,2),CM_leg_r(:,3),fm);
[v_leg_l(:,1),v_leg_l(:,2),v_leg_l(:,3)] = derivadas(CM_leg_l(:,1),CM_leg_l(:,2),CM_leg_l(:,3),fm);

[v_foot_r(:,1),v_foot_r(:,2),v_foot_r(:,3)] = derivadas(CM_foot_r(:,1),CM_foot_r(:,2),CM_foot_r(:,3),fm);
[v_foot_l(:,1),v_foot_l(:,2),v_foot_l(:,3)] = derivadas(CM_foot_l(:,1),CM_foot_l(:,2),CM_foot_l(:,3),fm);
%% Calculo de la aceleracion lineal de los segmentos
a_thigh_r = zeros(size(CM_thigh_r));% en la clase grabada usa simpre CM1 - preguntar
a_thigh_l = zeros(size(CM_thigh_l));

a_leg_r = zeros(size(CM_leg_r));
a_leg_l = zeros(size(CM_leg_l));

a_foot_r = zeros(size(CM_foot_r));
a_foot_l = zeros(size(CM_foot_l));

[a_thigh_r(:,1),a_thigh_r(:,2),a_thigh_r(:,3)] = derivadas(v_thigh_r(:,1),v_thigh_r(:,2),v_thigh_r(:,3),fm);
[a_thigh_l(:,1),a_thigh_l(:,2),a_thigh_l(:,3)] = derivadas(v_thigh_l(:,1),v_thigh_l(:,2),v_thigh_l(:,3),fm);

[a_leg_r(:,1),a_leg_r(:,2),a_leg_r(:,3)] = derivadas(v_leg_r(:,1),v_leg_r(:,2),v_leg_r(:,3),fm);
[a_leg_l(:,1),a_leg_l(:,2),a_leg_l(:,3)] = derivadas(v_leg_l(:,1),v_leg_l(:,2),v_leg_l(:,3),fm);

[a_foot_r(:,1),a_foot_r(:,2),a_foot_r(:,3)] = derivadas(v_foot_r(:,1),v_foot_r(:,2),v_foot_r(:,3),fm);
[a_foot_l(:,1),a_foot_l(:,2),a_foot_l(:,3)] = derivadas(v_foot_l(:,1),v_foot_l(:,2),v_foot_l(:,3),fm);


%% MOMENTOS DE INERCIA
%salen de las tablas 3.4, 3.5 y 3.6 respectivamente (apunte)
%y es el eje antero posterior de los segmentos (perpendicular al plano frontal)
%z es el eje medial lateral de los segmentos (perpendicular al plano sagital)
%x es el eje longitudinal de los segmentos
%%
%muslos
I_thigh_y = (-3557 + 37.1*A1 + 18.61*altura*100)/10000;
I_thigh_z = (-3690 + 32.02*A1 + 19.24*altura*100)/10000;
I_thigh_x = (-13.5 + 11.3*A1 - 2.28*altura*100)/10000;

%piernas
I_leg_y = (-1105 + 4.59*A1 + 6.63*altura*100)/10000;
I_leg_z = (-1152 + 4.594*A1 + 6.815*altura*100)/10000;
I_leg_x = (-70.5 + 1.134*A1 + 0.3*altura*100)/10000;

%pies
I_foot_y = (-100 + 0.480*A1 + 0.626*altura*100)/10000;
I_foot_z = (-97.09 + 0.414*A1 + 0.614*altura*100)/10000;
I_foot_x = (-15.48 + 0.144*A1 + 0.088*altura*100)/10000;

%%
%paso las velocidades angulares de grados a radianes oh yeaaah
%180______pi
%wxg______x
%x = wxg * pi / 180
%x=(wxg*pi)/180

w_thigh_r_x = (w_thigh_r_x * pi)./180;
w_thigh_r_y = (w_thigh_r_y * pi)./180;
w_thigh_r_z = (w_thigh_r_z * pi)./180;
w_thigh_l_x = (w_thigh_l_x * pi)./180;
w_thigh_l_y = (w_thigh_l_y * pi)./180;
w_thigh_l_z = (w_thigh_l_z * pi)./180;

w_leg_r_x = (w_leg_r_x * pi)./180;
w_leg_r_y = (w_leg_r_y * pi)./180;
w_leg_r_z = (w_leg_r_z * pi)./180;
w_leg_l_x = (w_leg_l_x * pi)./180;
w_leg_l_y = (w_leg_l_y * pi)./180;
w_leg_l_z = (w_leg_l_z * pi)./180;

w_foot_r_x = (w_foot_r_x * pi)./180;
w_foot_r_y = (w_foot_r_y * pi)./180;
w_foot_r_z = (w_foot_r_z * pi)./180;
w_foot_l_x = (w_foot_l_x * pi)./180;
w_foot_l_y = (w_foot_l_y * pi)./180;
w_foot_l_z = (w_foot_l_z * pi)./180;
%% Cantidad de movimiento / momento angular
%muslos
H_thigh_r_x = I_thigh_x*w_thigh_r_x;
H_thigh_r_y = I_thigh_y*w_thigh_r_y;
H_thigh_r_z = I_thigh_z*w_thigh_r_z;

H_thigh_l_x = I_thigh_x*w_thigh_l_x;
H_thigh_l_y = I_thigh_y*w_thigh_l_y;
H_thigh_l_z = I_thigh_z*w_thigh_l_z;

%piernas
H_leg_r_x = I_leg_x*w_leg_r_x;
H_leg_r_y = I_leg_y*w_leg_r_y;
H_leg_r_z = I_leg_z*w_leg_r_z;

H_leg_l_x = I_leg_x*w_leg_l_x;
H_leg_l_y = I_leg_y*w_leg_l_y;
H_leg_l_z = I_leg_z*w_leg_l_z;

%pies
H_foot_r_x = I_foot_x*w_foot_r_x;
H_foot_r_y = I_foot_y*w_foot_r_y;
H_foot_r_z = I_foot_z*w_foot_r_z;

H_foot_l_x = I_foot_x*w_foot_l_x;
H_foot_l_y = I_foot_y*w_foot_l_y;
H_foot_l_z = I_foot_z*w_foot_l_z;

%% Derivadas de cantidad de movimiento
[H1x,H1y,H1z] = derivadas(H_thigh_r_x,H_thigh_r_y,H_thigh_r_z,fm);
[H2x,H2y,H2z] = derivadas(H_thigh_l_x,H_thigh_l_y,H_thigh_l_z,fm);
[H3x,H3y,H3z] = derivadas(H_leg_r_x,H_leg_r_y,H_leg_r_z,fm);
[H4x,H4y,H4z] = derivadas(H_leg_l_x,H_leg_l_y,H_leg_l_z,fm);
[H5x,H5y,H5z] = derivadas(H_foot_r_x,H_foot_r_y,H_foot_r_z,fm);
[H6x,H6y,H6z] = derivadas(H_foot_l_x,H_foot_l_y,H_foot_l_z,fm);

%% LECTURA DE DATOS CINÉTICOS
%Leo los valores de fuerza de la plataforma 
%Recordemos que el sujeto pisa primero con el pie izquierdo
P1z = Fuerzas(1).channels.Fz1;
P2z = Fuerzas(2).channels.Fz2;

% figure;
% plot(P1z,'r','LineWidth',2);hold on;plot(P2z,'b','LineWidth',2);
% title('Fuerzas en z');
% grid on;

%Como la fuerza que ocurre primero es la fuerza en la plataforma 1
%Plataforma 1 - lado izquierdo
%Plataforma 2 - lado derecho

FLx = Fuerzas(1).channels.Fx1;
FLy = Fuerzas(1).channels.Fy1;
FLz = Fuerzas(1).channels.Fz1;
MLx = Fuerzas(1).channels.Mx1;
MLy = Fuerzas(1).channels.My1;
MLz = Fuerzas(1).channels.Mz1;

FRx = Fuerzas(2).channels.Fx2;
FRy = Fuerzas(2).channels.Fy2;
FRz = Fuerzas(2).channels.Fz2;
MRx = Fuerzas(2).channels.Mx2;
MRy = Fuerzas(2).channels.My2;
MRz = Fuerzas(2).channels.Mz2;
%% FILTRADO DE MOMENTOS
B_ = 0;
A_ = 0;
ffm=informacionFuerzas.frequency; %frec de muestreo
ffe=ffm/2;                       %frec de Nyquist
fwn=10/ffe;                       %elijo frecuencia de corte = 10Hz
[B_,A_]=butter(2,fwn);             %filtro Butterworth

for n=1:length(MLz)
    if isnan(MLx(n))
        MLx(n)=0;
    end
    
    if isnan(MLy(n))
        MLy(n)=0;
    end
    
    if isnan(MLz(n))
        MLz(n)=0;
    end
end
for n=1:length(MRz)
    if isnan(MRx(n))
        MRx(n)=0;
    end
    
    if isnan(MRy(n))
        MRy(n)=0;
    end
    
    if isnan(MRz(n))
        MRz(n)=0;
    end
end

MLx = filtfilt(B,A,MLx);
MLy = filtfilt(B,A,MLy);
MLz = filtfilt(B,A,MLz);
MRx = filtfilt(B,A,MRx);
MRy = filtfilt(B,A,MRy);
MRz = filtfilt(B,A,MRz);
%% Re muestreo de fuerzas
% En este caso particular las frecuencias de muestreo de los
% marcadores y las fuerzas son iguales, asi que no es necesario
%% LECTURA DE LOS CENTROS DE PRESION
CPr = marcadores.rGr;
CPl = marcadores.lGr;
%% RECORTE DE FUERZAS, MOMENTOS Y CENTROS DE PRESIÓN
%Se recortan las fuerzas, momentos y cp [inicio,fin]
%momentos[Nmm] -> [Nm] (/1000)
FRx = FRx(inicio:fin);
FRy = FRy(inicio:fin);
FRz = FRz(inicio:fin);
FLx = FLx(inicio:fin);
FLy = FLy(inicio:fin);
FLz = FLz(inicio:fin);

MRx = MRx(inicio:fin)./1000;
MRy = MRy(inicio:fin)./1000;
MRz = MRz(inicio:fin)./1000;
MLx = MLx(inicio:fin)./1000;
MLy = MLy(inicio:fin)./1000;
MLz = MLz(inicio:fin)./1000;

CPr = CPr(inicio:fin,:);
CPl = CPl(inicio:fin,:);
%%
% figure;
% plot(FLx,'r','LineWidth',2);hold on;plot(FLy,'g','LineWidth',2);hold on;plot(FLz,'b','LineWidth',2);
% title('Fueras del pie izquierdo sobre la plataforma');
% xlabel('Muestras');
% ylabel('N');
% legend('Fuerzas en X','Fuerza en Y','Fuerza en Z');
% grid on;
% 
% figure;
% plot(FRx,'r','LineWidth',2);hold on;plot(FRy,'g','LineWidth',2);hold on;plot(FRz,'b','LineWidth',2);
% title('Fueras del pie derecho sobre la plataforma');
% xlabel('Muestras');
% ylabel('N');
% legend('Fuerzas en X','Fuerza en Y','Fuerza en Z');
% grid on;

%De aqui veo que las fuerzas en z son positivos, por lo tanto
%las fuerzas registradas son en realidad las fuerzas de
%reaccion de la plataforma, debo multiplicar todas las
%fuerzas * -1
% 
% figure;
% plot(MLx,'r','LineWidth',2);hold on;plot(MLy,'g','LineWidth',2);hold on;plot(MLz,'b','LineWidth',2);
% title('Momentos del pie izquierdo sobre la plataforma');
% xlabel('Muestras');
% ylabel('Nm');
% legend('Momento en X','Momento en Y','Momento en Z');
% grid on;
% 
% figure;
% plot(MRx,'r','LineWidth',2);hold on;plot(MRy,'g','LineWidth',2);hold on;plot(MRz,'b','LineWidth',2);
% title('Momentos del pie derecho sobre la plataforma');
% xlabel('Muestras');
% ylabel('Nm');
% legend('Momento en X','Momento en Y','Momento en Z');
% grid on;

% figure;
% plot(CPl(:,1),'b','LineWidth',2);hold on;plot(CPl(:,2),'b','LineWidth',2);hold on;plot(CPl(:,3),'b','LineWidth',2);hold on;
% plot(CPr(:,1),'r','LineWidth',2 );hold on;plot(CPr(:,2),'r','LineWidth',2);hold on;plot(CPr(:,3),'r','LineWidth',2);
% title('Centro de presion');
% xlabel('Muestras');
% ylabel('E');
% grid on;
%% Invierto fuerzas y elimino componentes en x,y de los momentos
FRx = FRx.*(-1);
FRy = FRy.*(-1);
FRz = FRz.*(-1);

FLx = FLx.*(-1);
FLy = FLy.*(-1);
FLz = FLz.*(-1);

MLx = MLx.*(0);
MLy = MLy.*(0);

MRx = MRx.*(0);
MRy = MRy.*(0);
%% Cambio los NaN en los centros de presion por 0

for n=1:length(CPr)
    if isnan(CPr(n,1))
        CPr(n,1)=0;
    end
    
    if isnan(CPr(n,2))
        CPr(n,2)=0;
    end
    
    if isnan(CPr(n,3))
        CPr(n,3)=0;
    end
end

for n=1:length(CPl)
    if isnan(CPl(n,1))
        CPl(n,1)=0;
    end
    
    if isnan(CPl(n,2))
        CPl(n,2)=0;
    end
    
    if isnan(CPl(n,3))
        CPl(n,3)=0;
    end
end

%% Calculo de fuerzas

%% Tobillos
[F5x,F5y,F5z] = calculofuerzas(M_foot,a_foot_r,-FRx,-FRy,-FRz);
[F6x,F6y,F6z] = calculofuerzas(M_foot,a_foot_l,-FLx,-FLy,-FLz);

F5 = [F5x F5y F5z];
F6 = [F6x F6y F6z];

F5_PD = dot(F5,i_foot_r,2);
F5_ML = dot(F5,k_leg_r,2);
F5_AP = dot(F5,Ijoint_ankle_r,2);

F6_PD = dot(F6,i_foot_l,2);
F6_ML = -dot(F6,k_leg_l,2);
F6_AP = dot(F6,Ijoint_ankle_l,2);
%% Rodillas
[F3x,F3y,F3z] = calculofuerzas(M_leg,a_leg_r,-FRx,-FRy,-FRz);
[F4x,F4y,F4z] = calculofuerzas(M_leg,a_leg_l,-FLx,-FLy,-FLz);

F3 = [F3x F3y F3z];
F4 = [F4x F4y F4z];

F3_PD = dot(F3,i_leg_r,2);
F3_ML = dot(F3,k_thigh_r,2);
F3_AP = dot(F3,Ijoint_knee_r,2);

F4_PD = dot(F4,i_leg_l,2);
F4_ML = -dot(F4,k_thigh_l,2);
F4_AP = dot(F4,Ijoint_knee_l,2);
%% Caderas
[F1x,F1y,F1z] = calculofuerzas(M_thigh,a_thigh_r,-FRx,-FRy,-FRz);
[F2x,F2y,F2z] = calculofuerzas(M_thigh,a_thigh_l,-FLx,-FLy,-FLz);

F1 = [F1x F1y F1z];
F2 = [F2x F2y F2z];

F1_PD = dot(F1,i_thigh_r,2);
F1_ML = dot(F1,k_pelvis,2);
F1_AP = dot(F1,Ijoint_hip_r,2);

F2_PD = dot(F2,i_thigh_l,2);
F2_ML = -dot(F2,k_pelvis,2);
F2_AP = dot(F2,Ijoint_hip_l,2);
%% Recorte, interpolacion y normalizacion de las fuerzas
F1_anatomico = [F1_PD F1_ML F1_AP];
F2_anatomico = [F2_PD F2_ML F2_AP];
F3_anatomico = [F3_PD F3_ML F3_AP];
F4_anatomico = [F4_PD F4_ML F4_AP];
F5_anatomico = [F5_PD F5_ML F5_AP];
F6_anatomico = [F6_PD F6_ML F6_AP];

F1_recortado = F1_anatomico(RHS1-inicio:RHS2-inicio,:);
F2_recortado = F2_anatomico(1:LHS2-inicio,:);
F3_recortado = F3_anatomico(RHS1-inicio:RHS2-inicio,:);
F4_recortado = F4_anatomico(1:LHS2-inicio,:);
F5_recortado = F5_anatomico(RHS1-inicio:RHS2-inicio,:);
F6_recortado = F6_anatomico(1:LHS2-inicio,:);


F_1_x = InterpolaA100Muestras(F1_recortado(:,1));
F_1_y = InterpolaA100Muestras(F1_recortado(:,2));
F_1_z = InterpolaA100Muestras(F1_recortado(:,3));
F_2_x = InterpolaA100Muestras(F2_recortado(:,1));
F_2_y = InterpolaA100Muestras(F2_recortado(:,2));
F_2_z = InterpolaA100Muestras(F2_recortado(:,3));
F_3_x = InterpolaA100Muestras(F3_recortado(:,1));
F_3_y = InterpolaA100Muestras(F3_recortado(:,2));
F_3_z = InterpolaA100Muestras(F3_recortado(:,3));
F_4_x = InterpolaA100Muestras(F4_recortado(:,1));
F_4_y = InterpolaA100Muestras(F4_recortado(:,2));
F_4_z = InterpolaA100Muestras(F4_recortado(:,3));
F_5_x = InterpolaA100Muestras(F5_recortado(:,1));
F_5_y = InterpolaA100Muestras(F5_recortado(:,2));
F_5_z = InterpolaA100Muestras(F5_recortado(:,3));
F_6_x = InterpolaA100Muestras(F6_recortado(:,1));
F_6_y = InterpolaA100Muestras(F6_recortado(:,2));
F_6_z = InterpolaA100Muestras(F6_recortado(:,3));

F1_x = F_1_x./(A1);
F1_y = F_1_y./(A1);
F1_z = F_1_z./(A1);
F2_x = F_2_x./(A1);
F2_y = F_2_y./(A1);
F2_z = F_2_z./(A1);
F3_x = F_3_x./(A1);
F3_y = F_3_y./(A1);
F3_z = F_3_z./(A1);
F4_x = F_4_x./(A1);
F4_y = F_4_y./(A1);
F4_z = F_4_z./(A1);
F5_x = F_5_x./(A1);
F5_y = F_5_y./(A1);
F5_z = F_5_z./(A1);
F6_x = F_6_x./(A1);
F6_y = F_6_y./(A1);
F6_z = F_6_z./(A1);
%% Marca del toe off
%Calculamos el porcentaje del ciclo de marcha al que le
%corresponde el despegue del pie

% RHS2-RHS1 _____ 100%
% RTO-RHS1  _____   x ?

RTO_CM = round(((RTO-RHS1)*100)/(RHS2-RHS1));
LTO_CM = round(((LTO-LHS1)*100)/(LHS2-LHS1));
%% Graficas de las  fuerzas en direccion de ejes anatomicos
% figure;
% subplot(3,3,1);plot(F1_y,'LineWidth',2);hold on;plot(F2_y,'r','LineWidth',2);
% line([RTO_CM RTO_CM],[-1.5 1],'color','b','LineWidth',2,'LineStyle','--');
% line([LTO_CM LTO_CM],[-1.5 1],'color','r','LineWidth',2,'LineStyle','--');
% title('Fuerza medial lateral en cadera');
% legend('derecho','izquierdo');
% ylabel('N/Kg');
% grid on;
%  
% subplot(3,3,2);plot(F1_z,'LineWidth',2);hold on;plot(F2_z,'r','LineWidth',2);
% line([RTO_CM RTO_CM],[-4 4],'color','b','LineWidth',2,'LineStyle','--');
% line([LTO_CM LTO_CM],[-4 4],'color','r','LineWidth',2,'LineStyle','--');
% title('Fuerza antero posterior en cadera');
% ylabel('N/Kg');
% grid on;
% 
% subplot(3,3,3);plot(F1_x,'LineWidth',2);hold on;plot(F2_x,'r','LineWidth',2);
% line([RTO_CM RTO_CM],[-10 5],'color','b','LineWidth',2,'LineStyle','--');
% line([LTO_CM LTO_CM],[-10 5],'color','r','LineWidth',2,'LineStyle','--');
% title('Fuerza prox. distal en cadera');
% ylabel('N/Kg');
% grid on;
% 
% subplot(3,3,4);plot(F3_y,'LineWidth',2);hold on;plot(F4_y,'r','LineWidth',2);
% line([RTO_CM RTO_CM],[-1.5 0.5],'color','b','LineWidth',2,'LineStyle','--');
% line([LTO_CM LTO_CM],[-1.5 0.5],'color','r','LineWidth',2,'LineStyle','--');
% title('Fuerza medial lateral en rodilla');
% ylabel('N/Kg');
% grid on;
%  
% subplot(3,3,5);plot(F3_z,'LineWidth',2);hold on;plot(F4_z,'r','LineWidth',2);
% line([RTO_CM RTO_CM],[-2 6],'color','b','LineWidth',2,'LineStyle','--');
% line([LTO_CM LTO_CM],[-2 6],'color','r','LineWidth',2,'LineStyle','--');
% title('Fuerza antero posterior en rodilla');
% ylabel('N/Kg');
% grid on;
% 
% subplot(3,3,6);plot(F3_x,'LineWidth',2);hold on;plot(F4_x,'r','LineWidth',2);
% line([RTO_CM RTO_CM],[-15 5],'color','b','LineWidth',2,'LineStyle','--');
% line([LTO_CM LTO_CM],[-15 5],'color','r','LineWidth',2,'LineStyle','--');
% title('Fuerza prox. distal en rodilla');
% ylabel('N/Kg');
% grid on;
% 
% subplot(3,3,7);plot(F5_y,'LineWidth',2);hold on;plot(F6_y,'r','LineWidth',2);
% line([RTO_CM RTO_CM],[-1.5 0.5],'color','b','LineWidth',2,'LineStyle','--');
% line([LTO_CM LTO_CM],[-1.5 0.5],'color','r','LineWidth',2,'LineStyle','--');
% title('Fuerza medial lateral en tobillo');
% ylabel('N/Kg');
% grid on;
%  
% subplot(3,3,8);plot(F5_z,'LineWidth',2);hold on;plot(F6_z,'r','LineWidth',2);
% line([RTO_CM RTO_CM],[-15 5],'color','b','LineWidth',2,'LineStyle','--');
% line([LTO_CM LTO_CM],[-15 5],'color','r','LineWidth',2,'LineStyle','--');
% title('Fuerza antero posterior en tobillo');
% ylabel('N/Kg');
% grid on;
% 
% subplot(3,3,9);plot(F5_x,'LineWidth',2);hold on;plot(F6_x,'r','LineWidth',2);
% line([RTO_CM RTO_CM],[-4 2],'color','b','LineWidth',2,'LineStyle','--');
% line([LTO_CM LTO_CM],[-4 2],'color','r','LineWidth',2,'LineStyle','--');
% title('Fuerza prox. distal en tobillo');
% ylabel('N/Kg');
% grid on;
%% Momentos
%% Distsancias o brazos de palanca
d_foot_dis_r = CPr - CM_foot_r; %distancia distal pie derecho
d_foot_prox_r = pankle_r - CM_foot_r; %distancia proximal pie derecho
d_foot_dis_l = CPl - CM_foot_l;
d_foot_prox_l = pankle_l - CM_foot_l;

d_leg_dis_r = pankle_r - CM_leg_r;
d_leg_prox_r = pknee_r - CM_leg_r;
d_leg_dis_l = pankle_l - CM_leg_l;
d_leg_prox_l = pknee_l - CM_leg_l;

d_thigh_dis_r = pknee_r - CM_thigh_r;
d_thigh_prox_r = phip_r - CM_thigh_r;
d_thigh_dis_l = pknee_l - CM_thigh_l;
d_thigh_prox_l = phip_l - CM_thigh_l;
%% Momentos residuales
%(Mres = Tplaca + (dis_prox*F_tob_der) + (dis_dist*F_placa))
%% 6 segmento pie izquierdo
Mplat_l = [-MLx,-MLy,-MLz];
Fplat_l = [-FLx,-FLy,-FLz];
Mres_foot_l = Mplat_l + cross(d_foot_prox_l,F6) + cross(d_foot_dis_l,Fplat_l);

%De M = H_diff, H está en coordenadas locales. F_tob estan en coordenadas
%globales -> M_res en coordendas globales. M_res tiene que pasar a coordenadas locales para sacar M_tob en
%coordenadas locales. Ahora planteo sum(M)=H_diff -> M_tob + M_res = H_diff
%-> M_tob = H_diff - M_Res
%Desarrollo la matriz de rotacion para pasar de coordenadas globales a
%locales (i,j y k filas), v[x,y,z]=[i[x,y,z],j[x,y,z],k[x,y,z]].V[X,Y,Z]
%MOMENTO NETO del tobillo en coordenadas locales

M6x = H6x - dot(i_foot_l,Mres_foot_l,2);
M6y = H6y - dot(j_foot_l,Mres_foot_l,2);
M6z = H6z - dot(k_foot_l,Mres_foot_l,2);
M_6 = [M6x M6y M6z];

%MOMENTO NETO del tobillo en coordenadas globales
%Desarrollo la matriz de rotacion para pasar de coordenadas locales a
%globales (i,j y k columnas), V[Z,Y,Z]=[i,j y k columnas].V[x,y,z]

[M6] = delocalaglobal(i_foot_l,j_foot_l,k_foot_l,M_6);% Momento global para calculos de los momentos en la rodilla

%momentos en los ejes anotómicos
M6ie = -dot(M6,i_foot_l,2);
M6fe = dot(M6,k_leg_l,2);
M6Rie = dot(M6,Ijoint_ankle_l,2);
%% 5 segmento pie derecho
Mplat_r = [-MRx,-MRy,-MRz];
Fplat_r = [-FRx,-FRy,-FRz];
Mres_foot_r = Mplat_r + cross(d_foot_prox_r,F5) + cross(d_foot_dis_r,Fplat_r);

%De M = H_diff, H está en coordenadas locales. F_tob estan en coordenadas
%globales -> M_res en coordendas globales. M_res tiene que pasar a coordenadas locales para sacar M_tob en
%coordenadas locales. Ahora planteo sum(M)=H_diff -> M_tob + M_res = H_diff
%-> M_tob = H_diff - M_Res
%Desarrollo la matriz de rotacion para pasar de coordenadas globales a
%locales (i,j y k filas), v[x,y,z]=[i[x,y,z],j[x,y,z],k[x,y,z]].V[X,Y,Z]
%MOMENTO NETO del tobillo en coordenadas locales

M5x = H5x - dot(i_foot_r,Mres_foot_r,2);
M5y = H5y - dot(j_foot_r,Mres_foot_r,2);
M5z = H5z - dot(k_foot_r,Mres_foot_r,2);
M_5 = [M5x,M5y,M5z];

%MOMENTO NETO del tobillo en coordenadas globales
%Desarrollo la matriz de rotacion para pasar de coordenadas locales a
%globales (i,j y k columnas), V[Z,Y,Z]=[i,j y k columnas].V[x,y,z]

[M5] = delocalaglobal(i_foot_r,j_foot_r,k_foot_r,M_5);% Momento global para calculos de los momentos en la rodilla

%momentos en los ejes anotómicos
M5ie = -dot(M5,i_foot_r,2);
M5fe = dot(M5,k_leg_r,2);
M5Rie = -dot(M5,Ijoint_ankle_r,2);
%% 4 segmento pierna izquierda
Mres_leg_l = -M6 + cross(d_leg_prox_l,F4) - cross(d_leg_dis_l,F6);

M4x = H4x - dot(i_leg_l,Mres_leg_l,2);
M4y = H4y - dot(j_leg_l,Mres_leg_l,2);
M4z = H4z - dot(k_leg_l,Mres_leg_l,2);
M_4 = [M4x,M4y,M4z];

[M4] = delocalaglobal(i_leg_l,j_leg_l,k_leg_l,M_4);% Momento global para calculos de los momentos en la rodilla

M4aa = dot(M4,Ijoint_knee_l,2);
M4fe = dot(M4,k_thigh_l,2);
M4Rie = -dot(M4,i_leg_l,2);
%% 3 segmento pierna derecha
Mres_leg_r = -M5 + cross(d_leg_prox_r,F3) - cross(d_leg_dis_r,F5);

M3x = H3x - dot(i_leg_r,Mres_leg_r,2);
M3y = H3y - dot(j_leg_r,Mres_leg_r,2);
M3z = H3z - dot(k_leg_r,Mres_leg_r,2);
M_3 = [M3x,M3y,M3z];

[M3] = delocalaglobal(i_leg_r,j_leg_r,k_leg_r,M_3);% Momento global para calculos de los momentos en la rodilla

M3aa = -dot(M3,Ijoint_knee_r,2);
M3fe = dot(M3,k_thigh_r,2);
M3Rie = dot(M3,i_leg_r,2);
%% 2 segmento muslo izquierdo
Mres_thigh_l = -M4 + cross(d_thigh_prox_l,F2) - cross(d_thigh_dis_l,F4);

M2x = H2x - dot(i_thigh_l,Mres_thigh_l,2);
M2y = H2y - dot(j_thigh_l,Mres_thigh_l,2);
M2z = H2z - dot(k_thigh_l,Mres_thigh_l,2);
M_2 = [M2x,M2y,M2z];

[M2] = delocalaglobal(i_leg_l,j_leg_l,k_leg_l,M_2);% Momento global para calculos de los momentos en la rodilla

M2aa = dot(M2,Ijoint_hip_l,2);
M2fe = -dot(M2,k_pelvis,2);
M2Rie = -dot(M2,i_thigh_l,2);
%% 1 segmento muslo derecho
Mres_thigh_r = -M3 + cross(d_thigh_prox_r,F1) - cross(d_thigh_dis_r,F3);

M1x = H1x - dot(i_thigh_r,Mres_thigh_r,2);
M1y = H1y - dot(j_thigh_r,Mres_thigh_r,2);
M1z = H1z - dot(k_thigh_r,Mres_thigh_r,2);
M_1 = [M1x,M1y,M1z];

[M1] = delocalaglobal(i_leg_r,j_leg_r,k_leg_r,M_1);% Momento global para calculos de los momentos en la rodilla

M1aa = dot(M1,Ijoint_hip_l,2);
M1fe = -dot(M1,k_pelvis,2);
M1Rie = -dot(M1,i_thigh_l,2);
%% RECORTE E INTERPOLACION DE LOS MOMENTOS NETOS
%pie derecho
M5neto = [M5fe, M5ie, M5Rie];
M5neto_recortado = M5neto(RHS1-inicio:RHS2-inicio,:);

M5x_interpolado = InterpolaA100Muestras(M5neto_recortado(:,1));
M5y_interpolado = InterpolaA100Muestras(M5neto_recortado(:,2));
M5z_interpolado = InterpolaA100Muestras(M5neto_recortado(:,3));

M5x_interpoladoNorm = M5x_interpolado./(A1);
M5y_interpoladoNorm = M5y_interpolado./(A1);
M5z_interpoladoNorm = M5z_interpolado./(A1);

%pie izquierdo
M6neto = [M6fe, M6ie, M6Rie];
M6neto_recortado = M6neto(1:LHS2-inicio,:);

M6x_interpolado = InterpolaA100Muestras(M6neto_recortado(:,1));
M6y_interpolado = InterpolaA100Muestras(M6neto_recortado(:,2));
M6z_interpolado = InterpolaA100Muestras(M6neto_recortado(:,3));

M6x_interpoladoNorm = M6x_interpolado./(A1);
M6y_interpoladoNorm = M6y_interpolado./(A1);
M6z_interpoladoNorm = M6z_interpolado./(A1);

%rodrilla derecha
M3neto = [M3fe, M3aa, M3Rie];
M3neto_recortado = M3neto(RHS1-inicio:RHS2-inicio,:);

M3x_interpolado = InterpolaA100Muestras(M3neto_recortado(:,1));
M3y_interpolado = InterpolaA100Muestras(M3neto_recortado(:,2));
M3z_interpolado = InterpolaA100Muestras(M3neto_recortado(:,3));

M3x_interpoladoNorm = M3x_interpolado./(A1);
M3y_interpoladoNorm = M3y_interpolado./(A1);
M3z_interpoladoNorm = M3z_interpolado./(A1);

%rodrilla izquierda
M4neto = [M4fe, M4aa, M4Rie];
M4neto_recortado = M4neto(1:LHS2-inicio,:);

M4x_interpolado = InterpolaA100Muestras(M4neto_recortado(:,1));
M4y_interpolado = InterpolaA100Muestras(M4neto_recortado(:,2));
M4z_interpolado = InterpolaA100Muestras(M4neto_recortado(:,3));

M4x_interpoladoNorm = M4x_interpolado./(A1);
M4y_interpoladoNorm = M4y_interpolado./(A1);
M4z_interpoladoNorm = M4z_interpolado./(A1);

%cadera derecha
M1neto = [M1fe, M1aa, M1Rie];
M1neto_recortado = M1neto(RHS1-inicio:RHS2-inicio,:);

M1x_interpolado = InterpolaA100Muestras(M1neto_recortado(:,1));
M1y_interpolado = InterpolaA100Muestras(M1neto_recortado(:,2));
M1z_interpolado = InterpolaA100Muestras(M1neto_recortado(:,3));

M1x_interpoladoNorm = M1x_interpolado./(A1);
M1y_interpoladoNorm = M1y_interpolado./(A1);
M1z_interpoladoNorm = M1z_interpolado./(A1);

%cadera izquierda
M2neto = [M2fe, M2aa, M2Rie];
M2neto_recortado = M2neto(1:LHS2-inicio,:);

M2x_interpolado = InterpolaA100Muestras(M2neto_recortado(:,1));
M2y_interpolado = InterpolaA100Muestras(M2neto_recortado(:,2));
M2z_interpolado = InterpolaA100Muestras(M2neto_recortado(:,3));

M2x_interpoladoNorm = M2x_interpolado./(A1);
M2y_interpoladoNorm = M2y_interpolado./(A1);
M2z_interpoladoNorm = M2z_interpolado./(A1);


%% GRAFICA DE LOS MOMENTOS NETOS
figure;
subplot(3,3,7);plot(M5x_interpoladoNorm,'r','LineWidth',2);hold on;plot(M6x_interpoladoNorm,'g','LineWidth',2);
%line([RTO_CM RTO_CM],[-0.5 1.5],'color','r','LineWidth',2,'LineStyle','--');
%line([LTO_CM LTO_CM],[-0.5 1.5],'color','g','LineWidth',2,'LineStyle','--');
title('Momento plantar/dorsi flexión en tobillo');
legend('Momento tobillo derecho','Momento en tobillo izquierdo');
ylabel('Nm/Kg');
grid on;

subplot(3,3,8);plot(M5y_interpoladoNorm,'r','LineWidth',2);hold on;plot(-M6y_interpoladoNorm,'g','LineWidth',2);
%line([RTO_CM RTO_CM],[-0.4 0.4],'color','r','LineWidth',2,'LineStyle','--');
%line([LTO_CM LTO_CM],[-0.4 0.4],'color','g','LineWidth',2,'LineStyle','--');
title('Momento eversión/inversión en tobillo');
ylabel('Nm/Kg');
grid on;

subplot(3,3,9);plot(M5z_interpoladoNorm,'r','LineWidth',2);hold on;plot(M6z_interpoladoNorm,'g','LineWidth',2);
%line([RTO_CM RTO_CM],[-0.4 0.6],'color','r','LineWidth',2,'LineStyle','--');
%line([LTO_CM LTO_CM],[-0.4 0.6],'color','g','LineWidth',2,'LineStyle','--');
title('Momento rotación Int/Ext en tobillo');
ylabel('Nm/Kg');
grid on;

subplot(3,3,4);plot(M3x_interpoladoNorm,'r','LineWidth',2);hold on;plot(M4x_interpoladoNorm,'g','LineWidth',2);
%line([RTO_CM RTO_CM],[-0.2 0.05],'color','r','LineWidth',2,'LineStyle','--');
%line([LTO_CM LTO_CM],[-0.2 0.05],'color','g','LineWidth',2,'LineStyle','--');
title('Momento felx/ext rodilla');
ylabel('Nm/Kg');
grid on;

subplot(3,3,5);plot(-M3y_interpoladoNorm,'r','LineWidth',2);hold on;plot(-M4y_interpoladoNorm,'g','LineWidth',2);
%line([RTO_CM RTO_CM],[-0.6 0.05],'color','r','LineWidth',2,'LineStyle','--');
%line([LTO_CM LTO_CM],[-0.6 0.05],'color','g','LineWidth',2,'LineStyle','--');
title('Momento Abd/Add en rodilla');
ylabel('Nm/Kg');
grid on;

subplot(3,3,6);plot(M3z_interpoladoNorm,'r','LineWidth',2);hold on;plot(M4z_interpoladoNorm,'g','LineWidth',2);
%line([RTO_CM RTO_CM],[-0.2 0.05],'color','r','LineWidth',2,'LineStyle','--');
%line([LTO_CM LTO_CM],[-0.2 0.05],'color','g','LineWidth',2,'LineStyle','--');
title('Momento rotación Int/Ext en rodilla');
ylabel('Nm/Kg');
grid on;

subplot(3,3,1);plot(-M1x_interpoladoNorm,'r','LineWidth',2);hold on;plot(-M2x_interpoladoNorm,'g','LineWidth',2);
%line([RTO_CM RTO_CM],[-1 1],'color','r','LineWidth',2,'LineStyle','--');
%line([LTO_CM LTO_CM],[-1 1],'color','g','LineWidth',2,'LineStyle','--');
title('Momento flx/ext en cadera');
ylabel('Nm/Kg');
grid on;

subplot(3,3,2);plot(-M1y_interpoladoNorm,'r','LineWidth',2);hold on;plot(-M2y_interpoladoNorm,'g','LineWidth',2);
%line([RTO_CM RTO_CM],[-0.7 0.2],'color','r','LineWidth',2,'LineStyle','--');
%line([LTO_CM LTO_CM],[-0.7 0.2],'color','g','LineWidth',2,'LineStyle','--');
title('Momento Abd/Add en cadera');
ylabel('Nm/Kg');
grid on;

subplot(3,3,3);plot(M1z_interpoladoNorm,'r','LineWidth',2);hold on;plot(M2z_interpoladoNorm,'g','LineWidth',2);
%line([RTO_CM RTO_CM],[-0.12 0.12],'color','r','LineWidth',2,'LineStyle','--');
%line([LTO_CM LTO_CM],[-0.12 0.12],'color','g','LineWidth',2,'LineStyle','--');
title('Momento rotación Int/Ext en cadera');
ylabel('Nm/Kg');
grid on;
