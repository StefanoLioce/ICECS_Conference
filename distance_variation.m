%% Stefano Lioce - stefano.lioce@inria.fr
%
% We simulated the varactor diode SMV1408 of Skyworks on Advanced Design
% System (ADS) in a parametric sweep simulation.
% Specifically, we considered the ideal diode case (values of ciruit component given in the datasheet)
% The obtained S-parameter was saved in a touchstone file. 
% 
% In the CST environment, we simulated the radiating element proposed by OpenRIS,
% representing the varactor diode mediate lumped element -> touchstone file. 
%
% Once we have obtained the trend of the S parameter along the frequency,
% we import this data into MATLAB to obtain a characterisation from a system point of view. 
% Having defined the RIS-assisted communication model, we define the working frequency and
% check what is the actual phase value that we can associate with the unit cell of the RIS
% and what consequences it brings to the performance of the model (SNR, BER, ABR). 
%
% In this script the aim is the evaluation of performance variation for
% different position on Rx, considered the critical node in the communication.
% We want evaluate what happen if we fix the angles (in transmission and reception) 
% and we change the distance of Rx relative to the RIS.  
% In this script is considered the possibility of a LoS between Tx-Rx, and
% it is possible to notice that the performance increase when LoS link is
% present. 

%% MATLAB variable import
clear all
close all
clc

%% S-parameters V = [0:5:20] V
NumVbias = 5;
Vbias = (0:5:20);
frequenza = (3:.001:4);

for ii = 1:NumVbias
    pathNameADS{ii} = sprintf('/Users/slioce/Desktop/PhD/2024/Variabili ADS/Variazione Vbias/Sparameters%dV.s1p',Vbias(ii));
    varName = sprintf('Vbias_%dV',Vbias(ii));
    S_ADS.(varName) = read(rfdata.data,pathNameADS{ii});
end

figure();
subplot(2,1,1);
freq_ADS = S_ADS.Vbias_0V.Freq./1e9;
plot(freq_ADS,abs(reshape(S_ADS.Vbias_0V.S_Parameters(1,1,:),1,length(S_ADS.Vbias_0V.Freq))));
hold on, axis tight;
for ii = 2:NumVbias
    varName = sprintf('Vbias_%dV',Vbias(ii));
    plot(freq_ADS,abs(reshape(S_ADS.(varName).S_Parameters(1,1,:),1,length(S_ADS.(varName).Freq))));
end
hold off, xlabel('Frequency [GHz]', 'Interpreter', 'latex'), ylabel('$\mathrm{S_{11}}$ magnitude [dB]', 'Interpreter', 'latex');
legend('0V','5V','10V','15V','20V','Location','best','Interpreter','latex');
set(gca, 'TickLabelInterpreter', 'latex');
ax = gca;
ax.FontSize = 18;
lines = findall(gca, 'Type', 'Line'); 
set(lines, 'LineWidth', 3);

subplot(2,1,2);
plot(freq_ADS,rad2deg(angle(reshape(S_ADS.Vbias_0V.S_Parameters(1,1,:),1,length(S_ADS.Vbias_0V.Freq)))));
axis tight, hold on;
for ii = 2:NumVbias
    varName = sprintf('Vbias_%dV',Vbias(ii));
    plot(freq_ADS,rad2deg(angle(reshape(S_ADS.(varName).S_Parameters(1,1,:),1,length(S_ADS.(varName).Freq)))));
end
hold off, xlabel('Frequency [GHz]','Interpreter','latex'), ylabel('$\mathrm{S_{11}}$ phase [$^\circ$]','Interpreter','latex');
legend('0V','5V','10V','15V','20V','Location','best','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
lines = findall(gca, 'Type', 'Line'); 
set(lines, 'LineWidth', 3);
set(gca, 'TickLabelInterpreter', 'latex');
%set(gcf, 'Position', get(0, 'Screensize'));
% pathFigure ='/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/Figures';
% if ~exist(pathFigure, 'dir')
%     mkdir(pathFigure);
% end

%% Vbias-sweep
% R = 0.6 Ω, L = 0.7 nH, Cp = 0.21 pF

load("Matlab Variabili/S_Parameters_Vsweep.mat");
figure();

subplot(2,1,1),
plot(frequenza,mag2db(abs(SparamsV(:,1))),'LineStyle','-','LineWidth',3);hold on;
for ii = 2:size(SparamsV,2)
     plot(frequenza,mag2db(abs(SparamsV(:,ii))),'LineStyle','-','LineWidth',3);
end
axis tight;
xlabel('Frequency [GHz]','Interpreter','latex'), ylabel('$\mathrm{S_{11}}$ magnitude [dB]','Interpreter','latex');
legend('0V','5V','10V','15V','20V','Fontsize',18,'Location','best','Interpreter','latex');
%title('Magnitude S11 vs Vbias','Fontsize',18); hold off;
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

subplot(2,1,2), 
plot(frequenza,rad2deg(angle(SparamsV(:,1))),'LineStyle','-','LineWidth',3);hold on;
for ii = 2:size(SparamsV,2)
    plot(frequenza,(rad2deg(angle(SparamsV(:,ii)))),'LineStyle','-','LineWidth',3);
end
axis tight;
xlabel('Frequency [GHz]','Interpreter','latex'), ylabel('$\mathrm{S_{11}}$ phase [$\mathrm{^\circ}$]','Interpreter','latex');
legend('0V','5V','10V','15V','20V','Fontsize',18,'Location','best','Interpreter','latex');
%title('Phase S11 vs Vbias','Fontsize',18); hold off;
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

%%
c = physconst('LightSpeed'); % light speed
Frequency = 3.5e9; % frequenza(Idx_workFrequency)*10^9; %[GHz] - antenna element resonance frequncy 

n = 6; % multiplo di 2
N_ele = 2.^n; % sqrt of number of elemets - even number

%%
% In questa sezione determiniamo i reali valori di fase che possiamo
% associare agli elementi della RIS sulla base della frequenza di lavoro

[~, idx] = min(abs(frequenza - Frequency/1e9));
RealWorkFrequency = frequenza(idx)*1e9;
Condition = [sprintf('Frequency = %.2f[GHz]',Frequency/1e9); {'Ideal 0.21 pF/0.7 nH/0.6 Ohm'}];


PhaseValue = rad2deg(angle(SparamsV(idx,:))); ModValue = mag2db(abs(SparamsV(idx,:)));

space1 = {'Phase [°] | Magnitude [dB]'};
space = {'   '};
Vbias_0V =  [space1; strcat(num2str(PhaseValue(1)),{' | '}, num2str(ModValue(1)))];
Vbias_5V =  [space1; strcat(num2str(PhaseValue(2)),{' | '}, num2str(ModValue(2)))];
Vbias_10V = [space1; strcat(num2str(PhaseValue(3)),{' | '}, num2str(ModValue(3)))];
Vbias_15V = [space1; strcat(num2str(PhaseValue(4)),{' | '}, num2str(ModValue(4)))];
Vbias_20V = [space1; strcat(num2str(PhaseValue(5)),{' | '}, num2str(ModValue(5)))];

Table1 = table(Condition,Vbias_0V,Vbias_5V,Vbias_10V,Vbias_15V,Vbias_20V);
disp(Table1);

%% Selection of bias voltage to obtain a phase variation of 180° between ON and OFF state

PhaseDiff = zeros(length(PhaseValue));
for ii=1:length(PhaseValue)
    for jj = ii+1:length(PhaseValue)
        PhaseDiff(ii,jj) = PhaseValue(jj)-PhaseValue(ii);
        if PhaseDiff(ii,jj)<0
            PhaseDiff(ii,jj) = PhaseDiff(ii,jj) + 360;
        end
    end
end

PhaseDiff = abs(180-PhaseDiff);

% [minValue, linearIndex] = min(PhaseDiff(:));
% [row, col] = ind2sub(size(PhaseDiff), linearIndex);
row = 1; [ ~ ,col] = min(PhaseDiff(1,:));
%row = 1; col = 4;
% row corresponds to OFF state, while col correspons to ON state
PhaseRIS = [PhaseValue(row) PhaseValue(col)];
[Phase_min, ii_min] = min(abs(PhaseRIS));
[Phase_max, ii_max] = max(abs(PhaseRIS));
if row == ii_min
    disp(['Phase at ',num2str((row-1)*5), 'V  = ', num2str(PhaseRIS(ii_min)),'°']);
    disp(['Phase at ',num2str((col-1)*5), 'V  = ', num2str(PhaseRIS(ii_max)),'°']);
else
    disp(['Phase at ',num2str((col-1)*5), 'V  = ', num2str(PhaseRIS(ii_min)),'°']);
    disp(['Phase at ',num2str((row-1)*5), 'V  = ', num2str(PhaseRIS(ii_max)),'°']);
    col_temp = row;
    row = col;
    col = col_temp;
end

disp(['Phase difference between two states = ',num2str(PhaseRIS(ii_max)-PhaseRIS(ii_min)),'°']);

%%
lambda = c/RealWorkFrequency; %wavelength
k0 = 2*pi/lambda; %wave number
dx = lambda/2; %spacing along x-direction
dy = lambda/2; %spacing along y-direction
%% Channel model parameters
% NLOS Parameters
n_NLOS=3.19;          % Path Loss Exponent (Indoor Office NLOS)
sigma_NLOS=0;%abs(randn*8.29);      % Shadow Fading Term (dB) (Indoor Office NLOS)
b_NLOS=0.06;          % Path Loss Parameter (Indoor Office NLOS)
f0=24.2e9;            % Path Loss Parameter (GHz) (Indoor Office NLOS)

% LOS Parameters
n_LOS=1.73;           % Path Loss Exponent (Indoor Office LOS)
sigma_LOS=0;%abs(randn*3.02);       % Shadow Fading Term (dB) (Indoor Office LOS)
b_LOS=0;              % Path Loss Parameter (Indoor Office NLOS)

%%
% Generalized Element Radiation Pattern 
q=0.285;
Gain=pi;

%% Position of nodes
TX_loc = [5, 1, 3]; % receiver position
RX_loc = [5, 6, 3]; % transmitter position
RIS_loc = [0, 2, 2]; % RIS position

%% Distance variation 
% In this section we evaluate the position variation, keeping the same
% incident and reflected angle, and changing only the distance.
figure;
plot3(TX_loc(1),TX_loc(2),TX_loc(3),'ko','LineWidth',3);grid on;hold on;
plot3(RX_loc(1),RX_loc(2),RX_loc(3),'kx','LineWidth',3);
plot3(RIS_loc(1),RIS_loc(2),RIS_loc(3),'ksquare','LineWidth',3);
xlabel('x direction [m]','Interpreter','latex');ylabel('y direction [m]','Interpreter','latex');zlabel('z direction [m]','Interpreter','latex');
text(TX_loc(1),TX_loc(2),TX_loc(3),'  Tx','FontSize',18,'Interpreter','latex');
text(RX_loc(1),RX_loc(2),RX_loc(3),'  Rx','FontSize',18,'Interpreter','latex');
text(RIS_loc(1),RIS_loc(2),RIS_loc(3),'  RIS','FontSize',18,'Interpreter','latex');

ll_Rx = RX_loc(1) - RIS_loc(1);
mm_Rx = RX_loc(2) - RIS_loc(2);
nn_Rx = RX_loc(3) - RIS_loc(3);
if RIS_loc(1)<RX_loc(1)
    xx_Rx = linspace(RIS_loc(1),RX_loc(1));
else
    xx_Rx = linspace(RX_loc(1),RIS_loc(1));
end
yy_Rx = mm_Rx.*(xx_Rx-RIS_loc(1))/ll_Rx +RIS_loc(2);
zz_Rx = nn_Rx.*(yy_Rx-RIS_loc(2))/mm_Rx +RIS_loc(3);
plot3(xx_Rx,yy_Rx,zz_Rx,'LineStyle','--');

ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

xMax = 7; yMax = 6; zMax = 4;

x1_obs = 3; x2_obs = xMax; 
y1_obs = 3; y2_obs = 3.2;
z1_obs = 0; z2_obs = zMax;

axis([0 xMax 0 yMax 0 zMax]);
xx1 = x1_obs*ones(100); yy1 = y1_obs*ones(100); zz1 = linspace(z1_obs,z2_obs,100);
xx2 = x1_obs*ones(100); yy2 = y2_obs*ones(100); zz2 = linspace(z1_obs,z2_obs,100);
xx3 = x2_obs*ones(100); yy3 = y1_obs*ones(100); zz3 = linspace(z1_obs,z2_obs,100);
xx4 = x2_obs*ones(100); yy4 = y2_obs*ones(100); zz4 = linspace(z1_obs,z2_obs,100);

plot3(xx1,yy1,zz1,'r','LineWidth',3); plot3(xx2,yy2,zz2,'r','LineWidth',3); plot3(xx3,yy3,zz3,'r','LineWidth',3); plot3(xx4,yy4,zz4,'r','LineWidth',3);
xx11 = linspace(x1_obs,x2_obs,100); yy11 = y1_obs*ones(100); zz11 = z1_obs*ones(100);
xx22 = linspace(x1_obs,x2_obs,100); yy22 = y2_obs*ones(100); zz22 = z1_obs*ones(100);
xx33 = linspace(x1_obs,x2_obs,100); yy33 = y1_obs*ones(100); zz33 = z2_obs*ones(100);
xx44 = linspace(x1_obs,x2_obs,100); yy44 = y2_obs*ones(100); zz44 = z2_obs*ones(100);
plot3(xx11,yy11,zz11,'r','LineWidth',3); plot3(xx22,yy22,zz22,'r','LineWidth',3); plot3(xx33,yy33,zz33,'r','LineWidth',3); plot3(xx44,yy44,zz44,'r','LineWidth',3);
xx111 = x1_obs*ones(100); yy111 = linspace(y1_obs,y2_obs,100); zz111 = z1_obs*ones(100);
xx222 = x1_obs*ones(100); yy222 = linspace(y1_obs,y2_obs,100); zz222 = z2_obs*ones(100);
xx333 = x2_obs*ones(100); yy333 = linspace(y1_obs,y2_obs,100); zz333 = z1_obs*ones(100);
xx444 = x2_obs*ones(100); yy444 = linspace(y1_obs,y2_obs,100); zz444 = z2_obs*ones(100);
plot3(xx111,yy111,zz111,'r','LineWidth',3); plot3(xx222,yy222,zz222,'r','LineWidth',3); plot3(xx333,yy333,zz333,'r','LineWidth',3); plot3(xx444,yy444,zz444,'r','LineWidth',3);

[xx_TxRx, yy_TxRx, zz_TxRx] = SegmentTxRx(TX_loc,RX_loc);
plot3(xx_TxRx,yy_TxRx,zz_TxRx,'LineStyle','--');

hold off;
% Verifichiamo se c'è un'intersezione con l'ostacolo

LoSlink = 'yes';
for ii = 1:length(xx_TxRx)
    if xx_TxRx(ii)>=x1_obs && xx_TxRx(ii)<=x2_obs && yy_TxRx(ii)>=y1_obs && yy_TxRx(ii)<=y2_obs
        LoSlink = 'no';
        break
    end
end
disp(['Tx-Rx LoS link: ',LoSlink]);

%% distance variation
ll_Tx = TX_loc(1) - RIS_loc(1);
mm_Tx = TX_loc(2) - RIS_loc(2);
nn_Tx = TX_loc(3) - RIS_loc(3);
if RIS_loc(1)<TX_loc(1)
    xx_Tx = linspace(RIS_loc(1),TX_loc(1));
else
    xx_Tx = linspace(TX_loc(1),RIS_loc(1));
end
yy_Tx = mm_Tx.*(xx_Tx-RIS_loc(1))/ll_Tx +RIS_loc(2);
zz_Tx = nn_Tx.*(yy_Tx-RIS_loc(2))/mm_Tx +RIS_loc(3);
%plot3(xx_Tx,yy_Tx,zz_Tx);
% %% angle variation 
%     I_phi=sign(TX_loc(2)-RIS_loc(2));
%     phi_T_RIS_LOS  = I_phi* atand ( abs(RIS_loc(2)-TX_loc(2)) / abs(RIS_loc(1)-TX_loc(1)));
%     I_theta=sign(TX_loc(3)-RIS_loc(3));
%     theta_T_RIS_LOS=I_theta * asind ( abs (RIS_loc(3)-TX_loc(3))/d_T_RIS(n_Loc));

%%
% Poisson distribution for cluster generation
lambda_p = 1.8; %Value referred to 28 GHz

% Phase variation
Phi_var = exp(1i*0);

d_T_RIS = norm(TX_loc-RIS_loc);
%RIS arrival angles
I_phi=sign(TX_loc(2)-RIS_loc(2));
phi_T_RIS_LOS  = I_phi* atand ( abs(RIS_loc(2)-TX_loc(2)) / abs(RIS_loc(1)-TX_loc(1)));
I_theta=sign(TX_loc(3)-RIS_loc(3));
theta_T_RIS_LOS=I_theta * asind ( abs (RIS_loc(3)-TX_loc(3))/d_T_RIS);

% Tx departure angles
I_phi_Tx=sign(TX_loc(2)-RIS_loc(2));
phi_Tx_LOS = I_phi_Tx* atand ( abs(RIS_loc(2)-TX_loc(2))/abs(RIS_loc(1)-TX_loc(1)));
I_theta_Tx=sign(RIS_loc(3)-TX_loc(3));
theta_Tx_LOS=I_theta_Tx * asind (abs(RIS_loc(3)-TX_loc(3))/d_T_RIS);

array_RIS_LOS=zeros(1,N_ele);
array_RIS1_LOS=zeros(1,N_ele);
counter3=1;
for x=0:sqrt(N_ele)-1
    for y=0:sqrt(N_ele)-1
        Angle(counter3)=k0*dy*(x*sind(theta_T_RIS_LOS) + y*sind(phi_T_RIS_LOS)*cosd(theta_T_RIS_LOS));
        while Angle(counter3)>2*pi
            Angle(counter3) = Angle(counter3)-2*pi;
        end

        while Angle(counter3)<0
            Angle(counter3) = Angle(counter3)+2*pi;
        end

        array_RIS_LOS(counter3) = exp(1i*Angle(counter3));
        counter3=counter3+1;
    end
end

% path loss between Tx-RIS
L_dB_LOS=-20*log10(4*pi/lambda) - 10*n_LOS*(1+b_LOS*((RealWorkFrequency-f0)/f0))*log10(d_T_RIS) - randn*sigma_NLOS;
L_LOS=10^(L_dB_LOS/10);
%channel Tx-RIS
h=sqrt(L_LOS)*transpose(array_RIS_LOS)*sqrt(Gain*(cosd(theta_T_RIS_LOS)*cosd(phi_T_RIS_LOS))^(2*q))*exp(1i*2*pi*d_T_RIS/c)*Phi_var;

%% RIS-Rx
clear LoSlink;
N_RxPos = 10;
step_RxPos = floor(length(xx_Rx))./N_RxPos;
for n_Loc = 1:N_RxPos
    LoSlink{n_Loc} = sprintf('yes');
    RX_loc(n_Loc,:) = [xx_Rx(n_Loc*step_RxPos) yy_Rx(n_Loc*step_RxPos) zz_Rx(n_Loc*step_RxPos)];
    d_RIS_R(n_Loc) = norm(RIS_loc-RX_loc(n_Loc,:));
    [xx_TxRx(n_Loc,:), yy_TxRx(n_Loc,:), zz_TxRx(n_Loc,:)] = SegmentTxRx(TX_loc,RX_loc(n_Loc,:));
    for ii = 1:100
        if xx_TxRx(n_Loc,ii)>=x1_obs && xx_TxRx(n_Loc,ii)<=x2_obs && yy_TxRx(n_Loc,ii)>=y1_obs && yy_TxRx(n_Loc,ii)<=y2_obs
            LoSlink{n_Loc} = 'no';
            break
        end
    end

    % Elevation Departure Angle
    I_theta=sign(RX_loc(n_Loc,3)-RIS_loc(3));
    theta_Rx_RIS=I_theta * asind( abs(RX_loc(n_Loc,3)-RIS_loc(3))/d_RIS_R(n_Loc) ); % AoD of RIS

    % Azimuth Departure Angle
    I_phi=sign(RX_loc(n_Loc,2)-RIS_loc(2));
    phi_Rx_RIS=I_phi * atand( abs(RX_loc(n_Loc,2)-RIS_loc(2))/abs(RX_loc(n_Loc,1)-RIS_loc(1)));

    %Array Response of the RIS towards Rx
    array_2=zeros(1,N_ele);
    counter3=1;
    for x=0:sqrt(N_ele)-1
        for y=0:sqrt(N_ele)-1
            Angle(counter3)=k0*dy*(x*sind(theta_Rx_RIS) + y*sind(phi_Rx_RIS)*cosd(theta_Rx_RIS));

            while Angle(counter3)>2*pi
                Angle(counter3) = Angle(counter3)-2*pi;
            end

            while Angle(counter3)<0
                Angle(counter3) = Angle(counter3)+2*pi;
            end

            array_2(counter3) = exp(1i*Angle(counter3));

            counter3=counter3+1;
        end
    end
    %path loss RIS-Rx
    L_dB_LOS_2=-20*log10(4*pi/lambda) - 10*n_LOS*(1+b_LOS*((RealWorkFrequency-f0)/f0))*log10(d_RIS_R(n_Loc))- randn*sigma_LOS;
    L_LOS_2=10^(L_dB_LOS_2/10);
    % Generate g (Pure LOS)
    g(:,n_Loc)=sqrt(L_LOS_2)*sqrt(Gain*(cosd(theta_Rx_RIS)*cosd(phi_Rx_RIS))^(2*q))*transpose(array_2)*exp(1i*2*pi*d_RIS_R(n_Loc)/c)*Phi_var;

    % Tx-Rx without RIS
    [permittivity,conductivity] = buildingMaterialPermittivity("brick",RealWorkFrequency);
    epsilon0 = 8.854187817*10^-12;
    mi0 = 4*pi*10^-7;
    Z1 = sqrt(mi0/epsilon0);
    Z2 = sqrt(mi0/epsilon0*permittivity);
    Gamma_Wall = (Z2-Z1)/(Z2+Z1);
    Attenuation_Wall = -20*log10(abs(Gamma_Wall));

    % Generation of h_SISO with reflection
    RX_loc(n_Loc,1) = -RX_loc(n_Loc,1);
    d_T_R(n_Loc)=norm(TX_loc-RX_loc(n_Loc,:));
    [x_wall, y_wall, z_wall] = Points_distance(RX_loc(n_Loc,:),TX_loc);
    d_T_Wall(n_Loc) = norm(TX_loc-[x_wall y_wall z_wall]);
    d_Wall_R(n_Loc) = norm([x_wall y_wall z_wall]-RX_loc(n_Loc,:));
    %pathloss Tx-Rx
    % L_SISO_LOS_dB = -120+ 10*n_LOS*(1+b_LOS*((RealWorkFrequency-f0)/f0))*log10(d_T_Wall(n_Loc)*d_Wall_R(n_Loc))- Attenuation_Wall- randn*sigma_LOS; %link budget 2-rays
    % L_SISO_LOS_dB = -120 + 10*n_LOS*(1+b_LOS*((RealWorkFrequency-f0)/f0))*log10(TX_loc(1)*RX_loc(1))- 20*n_LOS*(1+b_LOS*((RealWorkFrequency-f0)/f0))*log10(norm([TX_loc(2) TX_loc(3)]-[RX_loc(2) RX_loc(3)]))- Attenuation_Wall- randn*sigma_LOS; %link budget 2-rays
    L_SISO_NLOS_dB = -20*log10(4*pi/lambda)-20*log10(4*pi/lambda) - 10*n_LOS*(1+b_LOS*((Frequency-f0)/f0))*log10(d_T_Wall(n_Loc))- 10*n_LOS*(1+b_LOS*((Frequency-f0)/f0))*log10(d_Wall_R(n_Loc))- Attenuation_Wall- randn*sigma_LOS;
    L_SISO_NLOS(n_Loc) = 10^(L_SISO_NLOS_dB/10); 
    array_Tx_SISO=1;
    array_Rx_SISO = 1;
    h_SISO(n_Loc) = sqrt(L_SISO_NLOS(n_Loc))*transpose(array_Rx_SISO)*array_Tx_SISO*exp(1i*2*pi*d_T_R(n_Loc)/c)*Phi_var;
    
    RX_loc(n_Loc,1) = -RX_loc(n_Loc,1);
    % Generation of LoS component between Tx-Rx
    
    if strcmp(LoSlink{n_Loc}, 'yes')
        d_T_R_LoS(n_Loc)=norm(TX_loc-RX_loc(n_Loc,:));
        L_dB_LoS_TxRx = -20*log10(4*pi/lambda) - 10*n_LOS*(1+b_LOS*((RealWorkFrequency-f0)/f0))*log10(d_T_R_LoS(n_Loc))- randn*sigma_LOS;
        L_LoS_TxRx = 10^(L_dB_LoS_TxRx/10);
        h_LoS_TxRx(n_Loc)=sqrt(L_LoS_TxRx)*transpose(array_Rx_SISO)*exp(1i*2*pi*d_T_R_LoS(n_Loc)/c)*Phi_var;
    else
        h_LoS_TxRx(n_Loc) = 0;
    end

    % Response of RIS
    counter3 = 1;
    for x=0:sqrt(N_ele)-1
        for y=0:sqrt(N_ele)-1
            %continuous phase values
            Angle_RIS(counter3) = k0*dy*(x*(sind(theta_T_RIS_LOS)+sind(theta_Rx_RIS)) + ...
                y*(sind(phi_T_RIS_LOS)*cosd(theta_T_RIS_LOS)+ sind(phi_Rx_RIS)*cosd(theta_Rx_RIS)));

            while Angle_RIS(counter3)>2*pi
                Angle_RIS(counter3) = Angle_RIS(counter3)-2*pi;
            end

            while Angle_RIS(counter3)<0
                Angle_RIS(counter3) = Angle_RIS(counter3)+2*pi;
            end

            % 1-bit quantized phase values
            if Angle_RIS(counter3)<=pi/2 || Angle_RIS(counter3) >=3/2*pi
                Angle_RISq(counter3) = 0;
                Angle_RISq_real(counter3) = ((db2mag(ModValue(row))).^2)*exp(-1i*deg2rad(PhaseValue(row)));

            else
                Angle_RISq(counter3) = pi;
                Angle_RISq_real(counter3) = ((db2mag(ModValue(col))).^2)*exp(-1i*deg2rad(PhaseValue(col)));

            end

            % 2-bits quantized phase values
            if Angle_RIS(counter3) >= pi/4 && Angle_RIS(counter3) <= 3/4*pi
                Angle_RISqq(counter3) = pi/2;
            elseif Angle_RIS(counter3) > 5/4*pi && Angle_RIS(counter3) <=7*pi/4
                Angle_RISqq(counter3) = 3*pi/2;
            elseif Angle_RIS(counter3) > 3/4*pi && Angle_RIS(counter3) <=5/4*pi
                Angle_RISqq(counter3) = pi;
            else
                Angle_RISqq(counter3) = 0;
            end

            Theta(counter3,counter3,n_Loc)=exp(-1i*Angle_RIS(counter3));
            Thetaq(counter3,counter3,n_Loc)=exp(-1i*Angle_RISq(counter3));
            Thetaqq(counter3,counter3,n_Loc)=exp(-1i*Angle_RISqq(counter3));
            Thetaq_real(counter3,counter3,n_Loc)=Angle_RISq_real(counter3);
            counter3=counter3+1;
        end
    end
end
%%
figure;
plot3(TX_loc(1),TX_loc(2),TX_loc(3),'ko','LineWidth',3);grid on;hold on;
plot3(RIS_loc(1),RIS_loc(2),RIS_loc(3),'ksquare','LineWidth',3);
for ii = 1:N_RxPos
    plot3(RX_loc(ii,1),RX_loc(ii,2),RX_loc(ii,3),'kx','LineWidth',3);
    text(RX_loc(ii,1), RX_loc(ii,2),RX_loc(ii,3),['$\mathrm{Rx_{' num2str(ii) '}}$'], 'FontSize', 18, 'Interpreter', 'latex');
    [xx_TxRx, yy_TxRx, zz_TxRx] = SegmentTxRx(TX_loc,RX_loc(ii,:));
    if strcmp(LoSlink{ii}, 'no')
        plot3(xx_TxRx,yy_TxRx,zz_TxRx,'LineStyle','--');
    else
        plot3(xx_TxRx,yy_TxRx,zz_TxRx,'LineStyle','-');
    end
end
%text(RX_loc(N_RxPos,1), RX_loc(N_RxPos,2),RX_loc(N_RxPos,3),'Rx', 'FontSize', 18, 'Interpreter', 'latex');
    
xlabel('x direction [m]','Interpreter','latex');ylabel('y direction [m]','Interpreter','latex');zlabel('z direction [m]','Interpreter','latex');
text(TX_loc(1),TX_loc(2),TX_loc(3),'  Tx','FontSize',18,'Interpreter','latex');
text(RIS_loc(1),RIS_loc(2),RIS_loc(3),'  RIS','FontSize',18,'Interpreter','latex');

ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

axis([0 xMax 0 yMax 0 zMax]);

plot3(xx1,yy1,zz1,'r','LineWidth',3); plot3(xx2,yy2,zz2,'r','LineWidth',3); plot3(xx3,yy3,zz3,'r','LineWidth',3); plot3(xx4,yy4,zz4,'r','LineWidth',3);
plot3(xx11,yy11,zz11,'r','LineWidth',3); plot3(xx22,yy22,zz22,'r','LineWidth',3); plot3(xx33,yy33,zz33,'r','LineWidth',3); plot3(xx44,yy44,zz44,'r','LineWidth',3);
plot3(xx111,yy111,zz111,'r','LineWidth',3); plot3(xx222,yy222,zz222,'r','LineWidth',3); plot3(xx333,yy333,zz333,'r','LineWidth',3); plot3(xx444,yy444,zz444,'r','LineWidth',3);
hold off;
%% Channel Tx-RIS-Rx
h_TxRx = h_SISO+h_LoS_TxRx;
for n_Loc = 1:N_RxPos
    Tot_Channel(n_Loc) = transpose(g(:,n_Loc))*Theta(:,:,n_Loc)*h+h_LoS_TxRx(n_Loc); %continuous phase valuse of RIS
    Tot_Channel_q(n_Loc) = transpose(g(:,n_Loc))*Thetaq(:,:,n_Loc)*h+h_LoS_TxRx(n_Loc); %1 bit quantized phase values
    Tot_Channel_qq(n_Loc) = transpose(g(:,n_Loc))*Thetaqq(:,:,n_Loc)*h+h_LoS_TxRx(n_Loc); %2 bits quantized phase values
    Tot_Channel_q_real(n_Loc) = transpose(g(:,n_Loc))*Thetaq_real(:,:,n_Loc)*h+h_LoS_TxRx(n_Loc); %real 1 bit quantized phase values

    %power of the channels
    Tt_Channel(n_Loc) = 20*log10(abs(Tot_Channel(n_Loc)));
    Tt_Channel_q(n_Loc) = 20*log10(abs(Tot_Channel_q(n_Loc)));
    Tt_Channel_qq(n_Loc) = 20*log10(abs(Tot_Channel_qq(n_Loc)));
    Tt_Channel_q_real(n_Loc) = 20*log10(abs(Tot_Channel_q_real(n_Loc)));
    Tt_Channel_SISO(n_Loc) = 20*log10(abs(h_TxRx(n_Loc)));

    Npoints_Power = 51;
    tx_power_dBm_real =  linspace(0,50,Npoints_Power);
    %received power
    for y = 1:Npoints_Power
        Prx(y,n_Loc) = tx_power_dBm_real(y)+ Tt_Channel(n_Loc);
        Prx_q(y,n_Loc) = tx_power_dBm_real(y) + Tt_Channel_q(n_Loc);
        Prx_qq(y,n_Loc) = tx_power_dBm_real(y) + Tt_Channel_qq(n_Loc);
        Prx_q_real(y,n_Loc) = tx_power_dBm_real(y) + Tt_Channel_q_real(n_Loc);
        Prx_SISO(y,n_Loc) = tx_power_dBm_real(y) + Tt_Channel_SISO(n_Loc);
    end

    % SNR
    Pn = -80;
    for y = 1:Npoints_Power
        SNR(y,n_Loc) = tx_power_dBm_real(y)+(10*log10(abs(Tot_Channel(n_Loc)).^2))-Pn;
        SNR_q(y,n_Loc) = tx_power_dBm_real(y)+(10*log10(abs(Tot_Channel_q(n_Loc)).^2))-Pn;
        SNR_qq(y,n_Loc) = tx_power_dBm_real(y)+(10*log10(abs(Tot_Channel_qq(n_Loc)).^2))-Pn;
        SNR_q_real(y,n_Loc) = tx_power_dBm_real(y)+(10*log10(abs(Tot_Channel_q_real(n_Loc)).^2))-Pn;
        SNR_SISO(y,n_Loc) = tx_power_dBm_real(y)+(10*log10(abs(h_SISO(n_Loc)+h_LoS_TxRx(n_Loc)).^2))-Pn;
    end
    for y = 1:Npoints_Power
        R_SISO(y,n_Loc) = (((log2(1+10.^(SNR_SISO(y,n_Loc)./10)))));
        R(y,n_Loc) = (((log2(1+10.^(SNR(y,n_Loc)./10)))));
        R_q(y,n_Loc) = (((log2(1+10.^(SNR_q(y,n_Loc)./10)))));
        R_qq(y,n_Loc) = (((log2(1+10.^(SNR_qq(y,n_Loc)./10)))));
        R_q_real(y,n_Loc) = (((log2(1+10.^(SNR_q_real(y,n_Loc)./10)))));
    end
end
for ii = 1:N_RxPos
    % legend_Text{ii} = sprintf('%.2f m',d_T_RIS+d_RIS_R(ii));
    % legend_TextSISO{ii} = sprintf('%.2f m',d_T_Wall(ii)+d_Wall_R(ii));
    %legend_Text{ii} = sprintf(['$\\mathrm{Rx_{' num2str(ii) ' }}$']);
    legend_Text{ii} = sprintf('$\\mathrm{Rx_{%d}},\\,\\mathrm{LoS\\ =\\ %s}$', ii, LoSlink{ii});

    %legend_TextSISO{ii} = sprintf('%.2f m',d_T_Wall(ii)+d_Wall_R(ii));
end
figure;
%subplot(2,2,1);
plot(tx_power_dBm_real,SNR,'LineWidth',3);
title('Continuous phases');
set(gca, 'TickLabelInterpreter', 'latex');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('SNR [dB]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

figure;
%subplot(2,2,2);
plot(tx_power_dBm_real,SNR_q,'LineWidth',3);
title('Quantized phases 1-bit');
set(gca, 'TickLabelInterpreter', 'latex');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('SNR [dB]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

figure;
%subplot(2,2,2);
plot(tx_power_dBm_real,SNR_qq,'LineWidth',3);
title('Quantized phases 2-bits');
set(gca, 'TickLabelInterpreter', 'latex');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('SNR [dB]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');


figure;
%subplot(2,2,3);
plot(tx_power_dBm_real,SNR_SISO,'LineWidth',3);
title('Without RIS');
set(gca, 'TickLabelInterpreter', 'latex');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('SNR [dB]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

figure;
%subplot(2,2,4);
plot(tx_power_dBm_real,SNR_q_real,'LineWidth',3);
title('Actual quantized phases 1-bit');
set(gca, 'TickLabelInterpreter', 'latex');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('SNR [dB]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

%%
for ii = 1:n_Loc
    clear SNR_negative 
    SNR_negative = find(SNR(:,ii)<0);
    if ~isempty(SNR_negative)
        idx = SNR_negative(end);
        R(1:idx,ii) = 0;
    end
end

for ii = 1:n_Loc
    clear SNR_negative 
    SNR_negative = find(SNR_q(:,ii)<0);
    if ~isempty(SNR_negative)
        idx = SNR_negative(end);
        R_q(1:idx,ii) = 0;
    end
end

for ii = 1:n_Loc
    clear SNR_negative 
    SNR_negative = find(SNR_SISO(:,ii)<0);
    if ~isempty(SNR_negative)
        idx = SNR_negative(end);
        R_SISO(1:idx,ii) = 0;
    end
end

for ii = 1:n_Loc
    clear SNR_negative 
    SNR_negative = find(SNR_q_real(:,ii)<0);
    if ~isempty(SNR_negative)
        idx = SNR_negative(end);
        R_q_real(1:idx,ii) = 0;
    end
end

figure;
plot(tx_power_dBm_real,R,'LineWidth',3);
title('Continuous phases');
set(gca, 'TickLabelInterpreter', 'latex');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('ABR [bits/s/Hz]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

figure;
plot(tx_power_dBm_real,R_q,'LineWidth',3);
title('Quantized phases 1-bit');
set(gca, 'TickLabelInterpreter', 'latex');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('ABR [bits/s/Hz]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

figure;
plot(tx_power_dBm_real,R_qq,'LineWidth',3);
title('Quantized phases 2-bits');
set(gca, 'TickLabelInterpreter', 'latex');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('ABR [bits/s/Hz]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

figure;
plot(tx_power_dBm_real,R_q_real,'LineWidth',3);
title('Actual quantized phases 1-bit');
set(gca, 'TickLabelInterpreter', 'latex');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('ABR [bits/s/Hz]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

figure;
plot(tx_power_dBm_real,R_SISO,'LineWidth',3);
title('Without RIS');
set(gca, 'TickLabelInterpreter', 'latex');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('ABR [bits/s/Hz]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

% figure(); 
% plot(tx_power_dBm_real,R_SISO,'LineWidth',3);
% hold on; axis tight;
% plot(tx_power_dBm_real,R,'LineWidth',3);
% plot(tx_power_dBm_real,R_q,'LineWidth',3);
% plot(tx_power_dBm_real,R_q_real,'LineWidth',3);
% 
% %plot(tx_power_dBm_real,R_qq_real);
% hold off;
% %title('Achievable Bit Rate vs Transmitted power');
% legend('wRIS','cRIS','1-qRIS','s1-qRIS','Location','best','Interpreter','latex');
% xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('ABR [bits/s/Hz]','Interpreter','latex');
% ax = gca;
% ax.FontSize = 24;
% set(gca, 'TickLabelInterpreter', 'latex');
% 
% ABR_results = [transpose(R_SISO); transpose(R); transpose(R_q); transpose(R_q_real)];
% 
% figure(); 
% plot(tx_power_dBm_real,SNR_SISO,'LineWidth',3);
% hold on; axis tight;
% plot(tx_power_dBm_real,SNR,'LineWidth',3);
% plot(tx_power_dBm_real,SNR_q,'LineWidth',3);
% plot(tx_power_dBm_real,SNR_q_real,'LineWidth',3);
% hold off;
% %title('Signal noise ratio vs Transmitted power');
% legend('wRIS','cRIS','1-qRIS','s1-qRIS','Location','best','Interpreter','latex');
% xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('SNR [dB]','Interpreter','latex');
% ax = gca;
% ax.FontSize = 24;
% set(gca, 'TickLabelInterpreter', 'latex');
% %set(gcf, 'Position', get(0, 'Screensize')); 
% 
% SNR_results= [transpose(SNR_SISO); transpose(SNR); transpose(SNR_q); transpose(SNR_q_real)];

%% Modulation random bit-stream QAM/OFDM
M = 64;
scs = 15;
carrier = nrCarrierConfig('SubcarrierSpacing',scs);
p = 1;
nrb = carrier.NSizeGrid;
pdsch = nrPDSCHConfig('NumLayers',p,'Modulation','64QAM');
[ind,info] = nrPDSCHIndices(carrier,pdsch);
numDataBits = info.G;
cws = randi([0 1],numDataBits,1);
%save("streamBit.mat","cws");
%cws = load("streamBit.mat");
%cws = cws.cws;
sym = nrPDSCH(carrier,pdsch,cws,'OutputDataType','single');
txGrid = nrResourceGrid(carrier,p);
txGrid(ind) = sym;
initialNSlot = carrier.NSlot;
[txWaveform,Info] = nrOFDMModulate(txGrid,scs,initialNSlot);

%% Tx Bit-stream  

gridTx = nrOFDMDemodulate(txWaveform,nrb,scs,initialNSlot);
bitTx = qamdemod(gridTx,M,'OutputType','bit');
%bitTxSoft = qamdemod(gridTx,M,'OutputType','approxllr');

%% Rx signal after circular convolution between TxSignal and impulse response of channel

tx_power_real = 10.^((tx_power_dBm_real-30)/10);
for jj = 1:n_Loc
    for ii = 1:length(tx_power_dBm_real)
        waveform_noNoise(:,ii,jj) = sqrt(tx_power_real(ii)).*(txWaveform*(abs(Tot_Channel(jj)))); % channel Tx-RIS-Rx
        waveform_q_noNoise(:,ii,jj) = sqrt(tx_power_real(ii)).*(txWaveform*(abs(Tot_Channel_q(jj)))); % channel Tx-RIS-Rx and 1-bit quantized phase
        waveform_qq_noNoise(:,ii,jj) = sqrt(tx_power_real(ii)).*(txWaveform*(abs(Tot_Channel_qq(jj)))); % channel Tx-RIS-Rx and 2-bits quantized phase
        waveform_SISO_noNoise(:,ii,jj) = sqrt(tx_power_real(ii)).*(txWaveform*(abs(h_TxRx(jj)))); %Tx-Rx without RIS
        waveform_q_real_noNoise(:,ii,jj) = sqrt(tx_power_real(ii)).*(txWaveform*(abs(Tot_Channel_q_real(jj)))); %Tx-Rx without RIS
    
    end
end
%%
numSimulation = 100;
for ii = 1:n_Loc
    for kk =1:length(tx_power_dBm_real)
        for jj = 1:numSimulation
            clear waveform waveform_q waveform_qq waveform_q_real waveform_SISO waveform_q_real
            waveform = awgn(waveform_noNoise(:,kk,ii),SNR(kk,ii),"measured");
            waveform_q = awgn(waveform_q_noNoise(:,kk,ii),SNR_q(kk,ii),"measured");
            waveform_qq = awgn(waveform_qq_noNoise(:,kk,ii),SNR_qq(kk,ii),"measured");
            waveform_q_real = awgn(waveform_q_real_noNoise(:,kk,ii),SNR_q(kk,ii),"measured");
            waveform_SISO = awgn(waveform_SISO_noNoise(:,kk,ii),SNR_SISO(kk,ii),"measured");

            % Demodulation OFDM of RxSignal
            clear gridRx gridRx_q gridRx_qq grid_SISO gridRx_q_real
            gridRx = nrOFDMDemodulate(waveform,nrb,scs,initialNSlot);
            gridRx_q = nrOFDMDemodulate(waveform_q,nrb,scs,initialNSlot);
            gridRx_qq = nrOFDMDemodulate(waveform_qq,nrb,scs,initialNSlot);
            gridRx_q_real = nrOFDMDemodulate(waveform_q_real,nrb,scs,initialNSlot);
            grid_SISO= nrOFDMDemodulate(waveform_SISO,nrb,scs,initialNSlot);

            % Demodulation QAM of RxSignal
            clear bitRx bitRx_q bitRx_qq bitRx_SISO bitRx_q_real
            bitRx = qamdemod(gridRx,M,'OutputType','bit');
            bitRx_q = qamdemod(gridRx_q,M,'OutputType','bit');
            bitRx_qq = qamdemod(gridRx_qq,M,'OutputType','bit');
            bitRx_q_real = qamdemod(gridRx_q_real,M,'OutputType','bit');
            bitRx_SISO = qamdemod(grid_SISO,M,'OutputType','bit');

            [number,ratio] = biterr(bitTx,bitRx);
            BitErrorRate(jj) = ratio*100; %percentage of error bits
            [number_q,ratio_q] = biterr(bitTx,bitRx_q);
            BitErrorRate_q(jj) = ratio_q*100; %percentage of error bits

            [number_qq,ratio_qq] = biterr(bitTx,bitRx_qq);
            BitErrorRate_qq(jj) = ratio_qq*100; %percentage of error bits

            [number_q_real,ratio_q_real] = biterr(bitTx,bitRx_q_real);
            BitErrorRate_q_real(jj) = ratio_q_real*100; %percentage of error bits

            [number_SISO,ratio_SISO] = biterr(bitTx,bitRx_SISO);
            BitErrorRate_SISO(jj) = ratio_SISO*100; %percentage of error bits
        end

        BER(kk,ii) = mean(BitErrorRate);
        BER_q(kk,ii) = mean(BitErrorRate_q);
        BER_qq(kk,ii) = mean(BitErrorRate_qq);
        BER_q_real(kk,ii) = mean(BitErrorRate_q_real);
        BER_SISO(kk,ii) = mean(BitErrorRate_SISO);
    end
end
%%
figure();
%subplot(2,2,1);
plot(tx_power_dBm_real, BER,'LineWidth',3);
title('Continuous phases');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('BER [\%]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

figure;
%subplot(2,2,2);
plot(tx_power_dBm_real, BER_q,'LineWidth',3);
title('Quantized phases 1-bit');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('BER [\%]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

%subplot(2,2,2);
figure();
plot(tx_power_dBm_real, BER_qq,'LineWidth',3);
title('Quantized phases 2-bits');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('BER [\%]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

figure;
%subplot(2,2,3);
plot(tx_power_dBm_real, BER_SISO,'LineWidth',3);
title('Withoud RIS');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('BER [\%]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

figure;
%subplot(2,2,4);
plot(tx_power_dBm_real, BER_q_real,'LineWidth',3);
title('Actual quantized phases 1-bit');
legend(legend_Text,'Location','best','Interpreter','latex');
xlabel('$\mathrm{P_T}$ [dBm]','Interpreter','latex'), ylabel('BER [\%]','Interpreter','latex');
ax = gca;
ax.FontSize = 18;
set(gca, 'TickLabelInterpreter', 'latex');

%% Functions
function [xx_TxRx, yy_TxRx, zz_TxRx] = SegmentTxRx(TX_loc,RX_loc)
ll_TxRx = RX_loc(1) - TX_loc(1);
mm_TxRx = RX_loc(2) - TX_loc(2);
nn_TxRx = RX_loc(3) - TX_loc(3);
if (ll_TxRx ~= 0) && (mm_TxRx ~= 0) && (nn_TxRx ~= 0)
    if TX_loc(1)<RX_loc(1)
        xx_TxRx = linspace(TX_loc(1),RX_loc(1));
    else
        xx_TxRx = linspace(RX_loc(1),TX_loc(1));
    end
    yy_TxRx = mm_TxRx.*(xx_TxRx-TX_loc(1))/ll_TxRx +TX_loc(2);
    zz_TxRx = nn_TxRx.*(yy_TxRx-TX_loc(2))/mm_TxRx +TX_loc(3);
elseif (ll_TxRx == 0) && (mm_TxRx ~= 0) && (nn_TxRx ~= 0)
    xx_TxRx = TX_loc(1).*ones(1,100);
    if TX_loc(2)<RX_loc(2)
        yy_TxRx = linspace(TX_loc(2),RX_loc(2));
    else
        yy_TxRx = linspace(RX_loc(2),TX_loc(2));
    end
    zz_TxRx = nn_TxRx.*(yy_TxRx-TX_loc(2))/mm_TxRx +TX_loc(3);
elseif (ll_TxRx ~= 0) && (mm_TxRx == 0) && (nn_TxRx ~= 0)
    yy_TxRx = TX_loc(2).*ones(1,100);
    if TX_loc(1)<RX_loc(1)
        xx_TxRx = linspace(TX_loc(1),RX_loc(1));
    else
        xx_TxRx = linspace(RX_loc(1),TX_loc(1));
    end
    zz_TxRx = nn_TxRx.*(xx_TxRx-TX_loc(1))/ll_TxRx +TX_loc(3);
elseif (ll_TxRx ~= 0) && (mm_TxRx ~= 0) && (nn_TxRx == 0)
    zz_TxRx = TX_loc(3).*ones(1,100);
    if TX_loc(1)<RX_loc(1)
        xx_TxRx = linspace(TX_loc(1),RX_loc(1));
    else
        xx_TxRx = linspace(RX_loc(1),TX_loc(1));
    end
    yy_TxRx = mm_TxRx.*(xx_TxRx-TX_loc(1))/ll_TxRx +TX_loc(2);
elseif (ll_TxRx == 0) && (mm_TxRx == 0) && (nn_TxRx ~= 0)
    xx_TxRx = TX_loc(1).*ones(1,100);
    yy_TxRx = TX_loc(2).*ones(1,100);
    if TX_loc(3)<RX_loc(3)
        zz_TxRx = linspace(TX_loc(3),RX_loc(3));
    else
        zz_TxRx = linspace(RX_loc(3),TX_loc(3));
    end
elseif (ll_TxRx == 0) && (mm_TxRx ~= 0) && (nn_TxRx == 0)
    xx_TxRx = TX_loc(1).*ones(1,100);
    zz_TxRx = TX_loc(3).*ones(1,100);
    if TX_loc(2)<RX_loc(2)
        yy_TxRx = linspace(TX_loc(2),RX_loc(2));
    else
        yy_TxRx = linspace(RX_loc(2),TX_loc(2));
    end
elseif (ll_TxRx ~= 0) && (mm_TxRx == 0) && (nn_TxRx == 0)
    yy_TxRx = TX_loc(2).*ones(1,100);
    zz_TxRx = TX_loc(3).*ones(1,100);
    if TX_loc(1)<RX_loc(1)
        xx_TxRx = linspace(TX_loc(1),RX_loc(1));
    else
        xx_TxRx = linspace(RX_loc(1),TX_loc(1));
    end
end
end
%% CREARE UNA TABELLA CON I VALORI DEL BER/SNR/ABR IN CORRISPONDENZA DELLE VARIE CONDIZIONI
% SNR_1bit_ideal = num2str(SNR_q_real(Visualization_point));
% ABR_1bit_ideal = num2str(R_q_real(Visualization_point));
% BER_1bit_real = num2str(BitErrorRate_q_real);
% for ii=1:size(SparamsC0V,2)-1
%     SNR_1bit_Cvariation{ii,1} = num2str(SNR_q_real_Cvariation(Visualization_point,ii));
%     SNR_1bit_Lvariation{ii,1} = num2str(SNR_q_real_Lvariation(Visualization_point,ii));
% 
%     ABR_1bit_Cvariation{ii,1} = num2str(R_q_real_Cvariation(Visualization_point,ii));
%     ABR_1bit_Lvariation{ii,1} = num2str(R_q_real_Lvariation(Visualization_point,ii));
% 
%     BER_1bit_Cvariation{ii,1} = num2str(BitErrorRate_q_real_Cvariation(ii));
%     BER_1bit_Lvariation{ii,1} = num2str(BitErrorRate_q_real_Lvariation(ii));
% end
% for ii = 1:size(SparamsR0V,2)
%     SNR_1bit_Rvariation{ii,1} = num2str(SNR_q_real_Rvariation(Visualization_point,ii));
%     ABR_1bit_Rvariation{ii,1} = num2str(R_q_real_Rvariation(Visualization_point,ii));
%     BER_1bit_Rvariation{ii,1} = num2str(BitErrorRate_q_real_Rvariation(ii));
% end
% Capacitance = {'CAPACITANCE  -> 0.11 pF';'             -> 0.13 pF';'             -> 0.15 pF';'             -> 0.17 pF';'             -> 0.19 pF';'             -> 0.23 pF';'             -> 0.25 pF';'             -> 0.27 pF';'             -> 0.29 pF';'             -> 0.31 pF'};
% Inductance = {'INDUCTANCE   -> 0.6  nH ';'             -> 0.62 nH';'             -> 0.64 nH';'             -> 0.66 nH';'             -> 0.68 nH';'             -> 0.72 nH';'             -> 0.74 nH';'             -> 0.76 nH';'             -> 0.78 nH';'             -> 0.8  nH'};
% 
% SNR_array = [space; SNR_SISO(Visualization_point);space;SNR(Visualization_point);SNR_qq(Visualization_point);SNR_q(Visualization_point); space;SNR_1bit_ideal; space; SNR_1bit_Cvariation; space; SNR_1bit_Lvariation; space; SNR_1bit_Rvariation; space; num2str(SNR_CminCmin); num2str(SNR_CminCmax); num2str(SNR_CmaxCmin); num2str(SNR_CmaxCmax)];
% ABR_array = [space; R_SISO(Visualization_point);space;R(Visualization_point);R_qq(Visualization_point); R_q(Visualization_point); space; ABR_1bit_ideal; space; ABR_1bit_Cvariation; space; ABR_1bit_Lvariation; space; ABR_1bit_Rvariation; space; num2str(R_CminCmin); num2str(R_CminCmax); num2str(R_CmaxCmin); num2str(R_CmaxCmax)];
% BER_array = [space; BitErrorRate_SISO;space;BitErrorRate; BitErrorRate_qq; BitErrorRate_q; space; BER_1bit_real; space; BER_1bit_Cvariation; space; BER_1bit_Lvariation; space; BER_1bit_Rvariation; space; num2str(BitErrorRate_CminCmin); num2str(BitErrorRate_CminCmax); num2str(BitErrorRate_CmaxCmin); num2str(BitErrorRate_CmaxCmax)];
% Condition1 = [sprintf('Frequency = %.2f[GHz]',Frequency/1e9); {'Without RIS'};{'0.21pF/0.45nH/0.6 Ohm'};{'Continuous phase value'};{'Ideal 2 bit'};{'Ideal 1 bit '};' ';{'Real 1 bit '};' ';Capacitance;' '; Inductance; ' ';Resistance; ' '; {'CminCmin'}; {'CminCmax'}; {'CmaxCmin'}; {'CmaxCmax'}];
% 
% Table2 = table(Condition1);
% Table2.('Signal Noise Ratio [dB]') = SNR_array;
% Table2.('Achievable Bit Rate [bits/sec/Hz]') = ABR_array;
% Table2.('Bit Error Rate [%]') = BER_array;
% disp(Table2);

%% 0 dBm

% % risultati n.1
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERSISO1.mat'); BitErrorRate_SISO_1_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERContinuous1.mat'); BitErrorRate_1_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERQuantized1.mat'); BitErrorRate_q_1_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERQuantizedReal1.mat'); BER_1bit_real_1_0dBm = BER_1bit_real; BER_1bit_real_1_0dBm = str2num(BER_1bit_real_1_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BER2bitQuantized1.mat'); BitErrorRate_qq_1_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERCapacitance1.mat'); BitErrorRate_q_real_Cvariation_1_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERInductance1.mat'); BitErrorRate_q_real_Lvariation_1_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.1/BERResistance1.mat'); BitErrorRate_q_real_Rvariation_1_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.2
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERSISO2.mat'); BitErrorRate_SISO_2_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERContinuous2.mat'); BitErrorRate_2_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERQuantized2.mat'); BitErrorRate_q_2_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERQuantizedReal2.mat'); BER_1bit_real_2_0dBm = BER_1bit_real; BER_1bit_real_2_0dBm = str2num(BER_1bit_real_2_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BER2bitQuantized2.mat'); BitErrorRate_qq_2_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERCapacitance2.mat'); BitErrorRate_q_real_Cvariation_2_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERInductance2.mat'); BitErrorRate_q_real_Lvariation_2_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.2/BERResistance2.mat'); BitErrorRate_q_real_Rvariation_2_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.3
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERSISO3.mat'); BitErrorRate_SISO_3_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERContinuous3.mat'); BitErrorRate_3_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERQuantized3.mat'); BitErrorRate_q_3_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERQuantizedReal3.mat'); BER_1bit_real_3_0dBm = BER_1bit_real; BER_1bit_real_3_0dBm = str2num(BER_1bit_real_3_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BER2bitQuantized3.mat'); BitErrorRate_qq_3_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERCapacitance3.mat'); BitErrorRate_q_real_Cvariation_3_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERInductance3.mat'); BitErrorRate_q_real_Lvariation_3_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.3/BERResistance3.mat'); BitErrorRate_q_real_Rvariation_3_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.4
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERSISO4.mat'); BitErrorRate_SISO_4_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERContinuous4.mat'); BitErrorRate_4_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERQuantized4.mat'); BitErrorRate_q_4_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERQuantizedReal4.mat'); BER_1bit_real_4_0dBm = BER_1bit_real; BER_1bit_real_4_0dBm = str2num(BER_1bit_real_4_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BER2bitQuantized4.mat'); BitErrorRate_qq_4_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERCapacitance4.mat'); BitErrorRate_q_real_Cvariation_4_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERInductance4.mat'); BitErrorRate_q_real_Lvariation_4_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.4/BERResistance4.mat'); BitErrorRate_q_real_Rvariation_4_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.5
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERSISO5.mat'); BitErrorRate_SISO_5_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERContinuous5.mat'); BitErrorRate_5_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERQuantized5.mat'); BitErrorRate_q_5_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERQuantizedReal5.mat'); BER_1bit_real_5_0dBm = BER_1bit_real; BER_1bit_real_5_0dBm = str2num(BER_1bit_real_5_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BER2bitQuantized5.mat'); BitErrorRate_qq_5_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERCapacitance5.mat'); BitErrorRate_q_real_Cvariation_5_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERInductance5.mat'); BitErrorRate_q_real_Lvariation_5_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.5/BERResistance5.mat'); BitErrorRate_q_real_Rvariation_5_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.6
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERSISO6.mat'); BitErrorRate_SISO_6_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERContinuous6.mat'); BitErrorRate_6_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERQuantized6.mat'); BitErrorRate_q_6_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERQuantizedReal6.mat'); BER_1bit_real_6_0dBm = BER_1bit_real; BER_1bit_real_6_0dBm = str2num(BER_1bit_real_6_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BER2bitQuantized6.mat'); BitErrorRate_qq_6_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERCapacitance6.mat'); BitErrorRate_q_real_Cvariation_6_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERInductance6.mat'); BitErrorRate_q_real_Lvariation_6_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.6/BERResistance6.mat'); BitErrorRate_q_real_Rvariation_6_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.7
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERSISO7.mat'); BitErrorRate_SISO_7_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERContinuous7.mat'); BitErrorRate_7_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERQuantized7.mat'); BitErrorRate_q_7_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERQuantizedReal7.mat'); BER_1bit_real_7_0dBm = BER_1bit_real; BER_1bit_real_7_0dBm = str2num(BER_1bit_real_7_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BER2bitQuantized7.mat'); BitErrorRate_qq_7_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERCapacitance7.mat'); BitErrorRate_q_real_Cvariation_7_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERInductance7.mat'); BitErrorRate_q_real_Lvariation_7_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.7/BERResistance7.mat'); BitErrorRate_q_real_Rvariation_7_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.8
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERSISO8.mat'); BitErrorRate_SISO_8_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERContinuous8.mat'); BitErrorRate_8_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERQuantized8.mat'); BitErrorRate_q_8_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERQuantizedReal8.mat'); BER_1bit_real_8_0dBm = BER_1bit_real; BER_1bit_real_8_0dBm = str2num(BER_1bit_real_8_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BER2bitQuantized8.mat'); BitErrorRate_qq_8_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERCapacitance8.mat'); BitErrorRate_q_real_Cvariation_8_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERInductance8.mat'); BitErrorRate_q_real_Lvariation_8_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.8/BERResistance8.mat'); BitErrorRate_q_real_Rvariation_8_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.9
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERSISO9.mat'); BitErrorRate_SISO_9_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERContinuous9.mat'); BitErrorRate_9_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERQuantized9.mat'); BitErrorRate_q_9_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERQuantizedReal9.mat'); BER_1bit_real_9_0dBm = BER_1bit_real; BER_1bit_real_9_0dBm = str2num(BER_1bit_real_9_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BER2bitQuantized9.mat'); BitErrorRate_qq_9_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERCapacitance9.mat'); BitErrorRate_q_real_Cvariation_9_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERInductance9.mat'); BitErrorRate_q_real_Lvariation_9_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.9/BERResistance9.mat'); BitErrorRate_q_real_Rvariation_9_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.10
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERSISO10.mat'); BitErrorRate_SISO_10_0dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERContinuous10.mat'); BitErrorRate_10_0dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERQuantized10.mat'); BitErrorRate_q_10_0dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERQuantizedReal10.mat'); BER_1bit_real_10_0dBm = BER_1bit_real; BER_1bit_real_10_0dBm = str2num(BER_1bit_real_10_0dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BER2bitQuantized10.mat'); BitErrorRate_qq_10_0dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERCapacitance10.mat'); BitErrorRate_q_real_Cvariation_10_0dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERInductance10.mat'); BitErrorRate_q_real_Lvariation_10_0dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/0 dBm/risultati n.10/BERResistance10.mat'); BitErrorRate_q_real_Rvariation_10_0dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% 
% %% 5 dBm
% 
% % risultati n.1
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERSISO1.mat'); BitErrorRate_SISO_1_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERContinuous1.mat'); BitErrorRate_1_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERQuantized1.mat'); BitErrorRate_q_1_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERQuantizedReal1.mat'); BER_1bit_real_1_5dBm = BER_1bit_real; BER_1bit_real_1_5dBm = str2num(BER_1bit_real_1_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BER2bitQuantized1.mat'); BitErrorRate_qq_1_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERCapacitance1.mat'); BitErrorRate_q_real_Cvariation_1_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERInductance1.mat'); BitErrorRate_q_real_Lvariation_1_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.1/BERResistance1.mat'); BitErrorRate_q_real_Rvariation_1_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.2
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERSISO2.mat'); BitErrorRate_SISO_2_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERContinuous2.mat'); BitErrorRate_2_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERQuantized2.mat'); BitErrorRate_q_2_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERQuantizedReal2.mat'); BER_1bit_real_2_5dBm = BER_1bit_real; BER_1bit_real_2_5dBm = str2num(BER_1bit_real_2_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BER2bitQuantized2.mat'); BitErrorRate_qq_2_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERCapacitance2.mat'); BitErrorRate_q_real_Cvariation_2_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERInductance2.mat'); BitErrorRate_q_real_Lvariation_2_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.2/BERResistance2.mat'); BitErrorRate_q_real_Rvariation_2_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% 
% % risultati n.3
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERSISO3.mat'); BitErrorRate_SISO_3_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERContinuous3.mat'); BitErrorRate_3_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERQuantized3.mat'); BitErrorRate_q_3_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERQuantizedReal3.mat'); BER_1bit_real_3_5dBm = BER_1bit_real; BER_1bit_real_3_5dBm = str2num(BER_1bit_real_3_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BER2bitQuantized3.mat'); BitErrorRate_qq_3_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERCapacitance3.mat'); BitErrorRate_q_real_Cvariation_3_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERInductance3.mat'); BitErrorRate_q_real_Lvariation_3_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.3/BERResistance3.mat'); BitErrorRate_q_real_Rvariation_3_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.4
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERSISO4.mat'); BitErrorRate_SISO_4_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERContinuous4.mat'); BitErrorRate_4_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERQuantized4.mat'); BitErrorRate_q_4_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERQuantizedReal4.mat'); BER_1bit_real_4_5dBm = BER_1bit_real; BER_1bit_real_4_5dBm = str2num(BER_1bit_real_4_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BER2bitQuantized4.mat'); BitErrorRate_qq_4_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERCapacitance4.mat'); BitErrorRate_q_real_Cvariation_4_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERInductance4.mat'); BitErrorRate_q_real_Lvariation_4_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.4/BERResistance4.mat'); BitErrorRate_q_real_Rvariation_4_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.5
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERSISO5.mat'); BitErrorRate_SISO_5_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERContinuous5.mat'); BitErrorRate_5_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERQuantized5.mat'); BitErrorRate_q_5_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERQuantizedReal5.mat'); BER_1bit_real_5_5dBm = BER_1bit_real; BER_1bit_real_5_5dBm = str2num(BER_1bit_real_5_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BER2bitQuantized5.mat'); BitErrorRate_qq_5_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERCapacitance5.mat'); BitErrorRate_q_real_Cvariation_5_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERInductance5.mat'); BitErrorRate_q_real_Lvariation_5_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.5/BERResistance5.mat'); BitErrorRate_q_real_Rvariation_5_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.6
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERSISO6.mat'); BitErrorRate_SISO_6_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERContinuous6.mat'); BitErrorRate_6_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERQuantized6.mat'); BitErrorRate_q_6_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERQuantizedReal6.mat'); BER_1bit_real_6_5dBm = BER_1bit_real; BER_1bit_real_6_5dBm = str2num(BER_1bit_real_6_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BER2bitQuantized6.mat'); BitErrorRate_qq_6_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERCapacitance6.mat'); BitErrorRate_q_real_Cvariation_6_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERInductance6.mat'); BitErrorRate_q_real_Lvariation_6_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.6/BERResistance6.mat'); BitErrorRate_q_real_Rvariation_6_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.7
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERSISO7.mat'); BitErrorRate_SISO_7_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERContinuous7.mat'); BitErrorRate_7_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERQuantized7.mat'); BitErrorRate_q_7_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERQuantizedReal7.mat'); BER_1bit_real_7_5dBm = BER_1bit_real; BER_1bit_real_7_5dBm = str2num(BER_1bit_real_7_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BER2bitQuantized7.mat'); BitErrorRate_qq_7_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERCapacitance7.mat'); BitErrorRate_q_real_Cvariation_7_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERInductance7.mat'); BitErrorRate_q_real_Lvariation_7_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.7/BERResistance7.mat'); BitErrorRate_q_real_Rvariation_7_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.8
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERSISO8.mat'); BitErrorRate_SISO_8_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERContinuous8.mat'); BitErrorRate_8_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERQuantized8.mat'); BitErrorRate_q_8_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERQuantizedReal8.mat'); BER_1bit_real_8_5dBm = BER_1bit_real; BER_1bit_real_8_5dBm = str2num(BER_1bit_real_8_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BER2bitQuantized8.mat'); BitErrorRate_qq_8_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERCapacitance8.mat'); BitErrorRate_q_real_Cvariation_8_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERInductance8.mat'); BitErrorRate_q_real_Lvariation_8_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.8/BERResistance8.mat'); BitErrorRate_q_real_Rvariation_8_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.9
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERSISO9.mat'); BitErrorRate_SISO_9_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERContinuous9.mat'); BitErrorRate_9_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERQuantized9.mat'); BitErrorRate_q_9_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERQuantizedReal9.mat'); BER_1bit_real_9_5dBm = BER_1bit_real; BER_1bit_real_9_5dBm = str2num(BER_1bit_real_9_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BER2bitQuantized9.mat'); BitErrorRate_qq_9_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERCapacitance9.mat'); BitErrorRate_q_real_Cvariation_9_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERInductance9.mat'); BitErrorRate_q_real_Lvariation_9_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.9/BERResistance9.mat'); BitErrorRate_q_real_Rvariation_9_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.10
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERSISO10.mat'); BitErrorRate_SISO_10_5dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERContinuous10.mat'); BitErrorRate_10_5dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERQuantized10.mat'); BitErrorRate_q_10_5dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERQuantizedReal10.mat'); BER_1bit_real_10_5dBm = BER_1bit_real; BER_1bit_real_10_5dBm = str2num(BER_1bit_real_10_5dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BER2bitQuantized10.mat'); BitErrorRate_qq_10_5dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERCapacitance10.mat'); BitErrorRate_q_real_Cvariation_10_5dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERInductance10.mat'); BitErrorRate_q_real_Lvariation_10_5dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/5 dBm/risultati n.10/BERResistance10.mat'); BitErrorRate_q_real_Rvariation_10_5dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% 
% %% 10 dBm
% 
% % risultati n.1
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERSISO1.mat'); BitErrorRate_SISO_1_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERContinuous1.mat'); BitErrorRate_1_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERQuantized1.mat'); BitErrorRate_q_1_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERQuantizedReal1.mat'); BER_1bit_real_1_10dBm = BER_1bit_real; BER_1bit_real_1_10dBm = str2num(BER_1bit_real_1_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BER2bitQuantized1.mat'); BitErrorRate_qq_1_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERCapacitance1.mat'); BitErrorRate_q_real_Cvariation_1_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERInductance1.mat'); BitErrorRate_q_real_Lvariation_1_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.1/BERResistance1.mat'); BitErrorRate_q_real_Rvariation_1_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.2
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERSISO2.mat'); BitErrorRate_SISO_2_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERContinuous2.mat'); BitErrorRate_2_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERQuantized2.mat'); BitErrorRate_q_2_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERQuantizedReal2.mat'); BER_1bit_real_2_10dBm = BER_1bit_real; BER_1bit_real_2_10dBm = str2num(BER_1bit_real_2_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BER2bitQuantized2.mat'); BitErrorRate_qq_2_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERCapacitance2.mat'); BitErrorRate_q_real_Cvariation_2_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERInductance2.mat'); BitErrorRate_q_real_Lvariation_2_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.2/BERResistance2.mat'); BitErrorRate_q_real_Rvariation_2_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.3
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERSISO3.mat'); BitErrorRate_SISO_3_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERContinuous3.mat'); BitErrorRate_3_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERQuantized3.mat'); BitErrorRate_q_3_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERQuantizedReal3.mat'); BER_1bit_real_3_10dBm = BER_1bit_real; BER_1bit_real_3_10dBm = str2num(BER_1bit_real_3_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BER2bitQuantized3.mat'); BitErrorRate_qq_3_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERCapacitance3.mat'); BitErrorRate_q_real_Cvariation_3_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERInductance3.mat'); BitErrorRate_q_real_Lvariation_3_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.3/BERResistance3.mat'); BitErrorRate_q_real_Rvariation_3_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.4
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERSISO4.mat'); BitErrorRate_SISO_4_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERContinuous4.mat'); BitErrorRate_4_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERQuantized4.mat'); BitErrorRate_q_4_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERQuantizedReal4.mat'); BER_1bit_real_4_10dBm = BER_1bit_real; BER_1bit_real_4_10dBm = str2num(BER_1bit_real_4_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BER2bitQuantized4.mat'); BitErrorRate_qq_4_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERCapacitance4.mat'); BitErrorRate_q_real_Cvariation_4_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERInductance4.mat'); BitErrorRate_q_real_Lvariation_4_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.4/BERResistance4.mat'); BitErrorRate_q_real_Rvariation_4_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.5
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERSISO5.mat'); BitErrorRate_SISO_5_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERContinuous5.mat'); BitErrorRate_5_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERQuantized5.mat'); BitErrorRate_q_5_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERQuantizedReal5.mat'); BER_1bit_real_5_10dBm = BER_1bit_real; BER_1bit_real_5_10dBm = str2num(BER_1bit_real_5_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BER2bitQuantized5.mat'); BitErrorRate_qq_5_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERCapacitance5.mat'); BitErrorRate_q_real_Cvariation_5_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERInductance5.mat'); BitErrorRate_q_real_Lvariation_5_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.5/BERResistance5.mat'); BitErrorRate_q_real_Rvariation_5_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.6
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERSISO6.mat'); BitErrorRate_SISO_6_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERContinuous6.mat'); BitErrorRate_6_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERQuantized6.mat'); BitErrorRate_q_6_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERQuantizedReal6.mat'); BER_1bit_real_6_10dBm = BER_1bit_real; BER_1bit_real_6_10dBm = str2num(BER_1bit_real_6_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BER2bitQuantized6.mat'); BitErrorRate_qq_6_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERCapacitance6.mat'); BitErrorRate_q_real_Cvariation_6_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERInductance6.mat'); BitErrorRate_q_real_Lvariation_6_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.6/BERResistance6.mat'); BitErrorRate_q_real_Rvariation_6_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.7
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERSISO7.mat'); BitErrorRate_SISO_7_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERContinuous7.mat'); BitErrorRate_7_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERQuantized7.mat'); BitErrorRate_q_7_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERQuantizedReal7.mat'); BER_1bit_real_7_10dBm = BER_1bit_real; BER_1bit_real_7_10dBm = str2num(BER_1bit_real_7_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BER2bitQuantized7.mat'); BitErrorRate_qq_7_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERCapacitance7.mat'); BitErrorRate_q_real_Cvariation_7_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERInductance7.mat'); BitErrorRate_q_real_Lvariation_7_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.7/BERResistance7.mat'); BitErrorRate_q_real_Rvariation_7_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.8
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERSISO8.mat'); BitErrorRate_SISO_8_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERContinuous8.mat'); BitErrorRate_8_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERQuantized8.mat'); BitErrorRate_q_8_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERQuantizedReal8.mat'); BER_1bit_real_8_10dBm = BER_1bit_real; BER_1bit_real_8_10dBm = str2num(BER_1bit_real_8_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BER2bitQuantized8.mat'); BitErrorRate_qq_8_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERCapacitance8.mat'); BitErrorRate_q_real_Cvariation_8_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERInductance8.mat'); BitErrorRate_q_real_Lvariation_8_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.8/BERResistance8.mat'); BitErrorRate_q_real_Rvariation_8_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.9
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERSISO9.mat'); BitErrorRate_SISO_9_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERContinuous9.mat'); BitErrorRate_9_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERQuantized9.mat'); BitErrorRate_q_9_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERQuantizedReal9.mat'); BER_1bit_real_9_10dBm = BER_1bit_real; BER_1bit_real_9_10dBm = str2num(BER_1bit_real_9_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BER2bitQuantized9.mat'); BitErrorRate_qq_9_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERCapacitance9.mat'); BitErrorRate_q_real_Cvariation_9_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERInductance9.mat'); BitErrorRate_q_real_Lvariation_9_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.9/BERResistance9.mat'); BitErrorRate_q_real_Rvariation_9_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% %
% % risultati n.10
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERSISO10.mat'); BitErrorRate_SISO_10_10dBm = BitErrorRate_SISO; clear BitErrorRate_SISO;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERContinuous10.mat'); BitErrorRate_10_10dBm = BitErrorRate; clear BitErrorRate;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERQuantized10.mat'); BitErrorRate_q_10_10dBm = BitErrorRate_q; clear BitErrorRate_q;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERQuantizedReal10.mat'); BER_1bit_real_10_10dBm = BER_1bit_real; BER_1bit_real_10_10dBm = str2num(BER_1bit_real_10_10dBm); clear BER_1bit_real;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BER2bitQuantized10.mat'); BitErrorRate_qq_10_10dBm = BitErrorRate_qq; clear BitErrorRate_qq;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERCapacitance10.mat'); BitErrorRate_q_real_Cvariation_10_10dBm = BitErrorRate_q_real_Cvariation; clear BitErrorRate_q_real_Cvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERInductance10.mat'); BitErrorRate_q_real_Lvariation_10_10dBm = BitErrorRate_q_real_Lvariation; clear BitErrorRate_q_real_Lvariation;
% load('/Users/slioce/Desktop/PhD/2024/PAPERS/circuit parameter vs system parameter/risultati BER Matlab/3.5 GHz/10 dBm/risultati n.10/BERResistance10.mat'); BitErrorRate_q_real_Rvariation_10_10dBm = BitErrorRate_q_real_Rvariation; clear BitErrorRate_q_real_Rvariation;
% 
% %% 0 dBm
% BitErrorRate_SISO_results_0dBm = [BitErrorRate_SISO_1_0dBm; BitErrorRate_SISO_2_0dBm; BitErrorRate_SISO_3_0dBm; BitErrorRate_SISO_4_0dBm; BitErrorRate_SISO_5_0dBm; BitErrorRate_SISO_6_0dBm; BitErrorRate_SISO_7_0dBm; BitErrorRate_SISO_8_0dBm; BitErrorRate_SISO_9_0dBm; BitErrorRate_SISO_10_0dBm];
% 
% BitErrorRate_results_0dBm = [BitErrorRate_1_0dBm; BitErrorRate_2_0dBm; BitErrorRate_3_0dBm; BitErrorRate_4_0dBm; BitErrorRate_5_0dBm; BitErrorRate_6_0dBm; BitErrorRate_7_0dBm; BitErrorRate_8_0dBm; BitErrorRate_9_0dBm; BitErrorRate_10_0dBm];
% 
% BitErrorRate_q_results_0dBm = [BitErrorRate_q_1_0dBm; BitErrorRate_q_2_0dBm; BitErrorRate_q_3_0dBm; BitErrorRate_q_4_0dBm; BitErrorRate_q_5_0dBm; BitErrorRate_q_6_0dBm; BitErrorRate_q_7_0dBm; BitErrorRate_q_8_0dBm; BitErrorRate_q_9_0dBm; BitErrorRate_q_10_0dBm];
% 
% BER_1bit_real_results_0dBm = [BER_1bit_real_1_0dBm; BER_1bit_real_2_0dBm; BER_1bit_real_3_0dBm; BER_1bit_real_4_0dBm; BER_1bit_real_5_0dBm; BER_1bit_real_6_0dBm; BER_1bit_real_7_0dBm; BER_1bit_real_8_0dBm; BER_1bit_real_9_0dBm; BER_1bit_real_10_0dBm];
% 
% BitErrorRate_qq_results_0dBm = [BitErrorRate_qq_1_0dBm; BitErrorRate_qq_2_0dBm; BitErrorRate_qq_3_0dBm; BitErrorRate_qq_4_0dBm; BitErrorRate_qq_5_0dBm; BitErrorRate_qq_6_0dBm; BitErrorRate_qq_7_0dBm; BitErrorRate_qq_8_0dBm; BitErrorRate_qq_9_0dBm; BitErrorRate_qq_10_0dBm];
% 
% BitErrorRate_q_real_Cvariation_results_0dBm = [BitErrorRate_q_real_Cvariation_1_0dBm; BitErrorRate_q_real_Cvariation_2_0dBm; BitErrorRate_q_real_Cvariation_3_0dBm; BitErrorRate_q_real_Cvariation_4_0dBm; BitErrorRate_q_real_Cvariation_5_0dBm; BitErrorRate_q_real_Cvariation_6_0dBm; BitErrorRate_q_real_Cvariation_7_0dBm; BitErrorRate_q_real_Cvariation_8_0dBm; BitErrorRate_q_real_Cvariation_9_0dBm; BitErrorRate_q_real_Cvariation_10_0dBm];
% 
% BitErrorRate_q_real_Lvariation_results_0dBm = [BitErrorRate_q_real_Lvariation_1_0dBm; BitErrorRate_q_real_Lvariation_2_0dBm; BitErrorRate_q_real_Lvariation_3_0dBm; BitErrorRate_q_real_Lvariation_4_0dBm; BitErrorRate_q_real_Lvariation_5_0dBm; BitErrorRate_q_real_Lvariation_6_0dBm; BitErrorRate_q_real_Lvariation_7_0dBm; BitErrorRate_q_real_Lvariation_8_0dBm; BitErrorRate_q_real_Lvariation_9_0dBm; BitErrorRate_q_real_Lvariation_10_0dBm];
% 
% BitErrorRate_q_real_Rvariation_results_0dBm = [BitErrorRate_q_real_Rvariation_1_0dBm; BitErrorRate_q_real_Rvariation_2_0dBm; BitErrorRate_q_real_Rvariation_3_0dBm; BitErrorRate_q_real_Rvariation_4_0dBm; BitErrorRate_q_real_Rvariation_5_0dBm; BitErrorRate_q_real_Rvariation_6_0dBm; BitErrorRate_q_real_Rvariation_7_0dBm; BitErrorRate_q_real_Rvariation_8_0dBm; BitErrorRate_q_real_Rvariation_9_0dBm; BitErrorRate_q_real_Rvariation_10_0dBm];
% 
% BitErrorRate_SISO_mean_0dBm = mean(BitErrorRate_SISO_results_0dBm);
% BitErrorRate_mean_0dBm = mean(BitErrorRate_results_0dBm);
% BitErrorRate_q_mean_0dBm = mean(BitErrorRate_q_results_0dBm);
% BER_1bit_real_mean_0dBm = mean(BER_1bit_real_results_0dBm);
% BitErrorRate_qq_mean_0dBm = mean(BitErrorRate_qq_results_0dBm);
% BitErrorRate_q_real_Cvariation_mean_0dBm = mean(BitErrorRate_q_real_Cvariation_results_0dBm);
% BitErrorRate_q_real_Lvariation_mean_0dBm = mean(BitErrorRate_q_real_Lvariation_results_0dBm);
% BitErrorRate_q_real_Rvariation_mean_0dBm = mean(BitErrorRate_q_real_Rvariation_results_0dBm);
% 
% BitErrorRate_SISO_var_0dBm = var(BitErrorRate_SISO_results_0dBm);
% BitErrorRate_var_0dBm = var(BitErrorRate_results_0dBm);
% BitErrorRate_q_var_0dBm = var(BitErrorRate_q_results_0dBm);
% BER_1bit_real_var_0dBm = var(BER_1bit_real_results_0dBm);
% BitErrorRate_qq_var_0dBm = var(BitErrorRate_qq_results_0dBm);
% BitErrorRate_q_real_Cvariation_var_0dBm = var(BitErrorRate_q_real_Cvariation_results_0dBm);
% BitErrorRate_q_real_Lvariation_var_0dBm = var(BitErrorRate_q_real_Lvariation_results_0dBm);
% BitErrorRate_q_real_Rvariation_var_0dBm = var(BitErrorRate_q_real_Rvariation_results_0dBm);
% 
% %% 5 dBm
% BitErrorRate_SISO_results_5dBm = [BitErrorRate_SISO_1_5dBm; BitErrorRate_SISO_2_5dBm; BitErrorRate_SISO_3_5dBm; BitErrorRate_SISO_4_5dBm; BitErrorRate_SISO_5_5dBm; BitErrorRate_SISO_6_5dBm; BitErrorRate_SISO_7_5dBm; BitErrorRate_SISO_8_5dBm; BitErrorRate_SISO_9_5dBm; BitErrorRate_SISO_10_5dBm];
% 
% BitErrorRate_results_5dBm = [BitErrorRate_1_5dBm; BitErrorRate_2_5dBm; BitErrorRate_3_5dBm; BitErrorRate_4_5dBm; BitErrorRate_5_5dBm; BitErrorRate_6_5dBm; BitErrorRate_7_5dBm; BitErrorRate_8_5dBm; BitErrorRate_9_5dBm; BitErrorRate_10_5dBm];
% 
% BitErrorRate_q_results_5dBm = [BitErrorRate_q_1_5dBm; BitErrorRate_q_2_5dBm; BitErrorRate_q_3_5dBm; BitErrorRate_q_4_5dBm; BitErrorRate_q_5_5dBm; BitErrorRate_q_6_5dBm; BitErrorRate_q_7_5dBm; BitErrorRate_q_8_5dBm; BitErrorRate_q_9_5dBm; BitErrorRate_q_10_5dBm];
% 
% BER_1bit_real_results_5dBm = [BER_1bit_real_1_5dBm; BER_1bit_real_2_5dBm; BER_1bit_real_3_5dBm; BER_1bit_real_4_5dBm; BER_1bit_real_5_5dBm; BER_1bit_real_6_5dBm; BER_1bit_real_7_5dBm; BER_1bit_real_8_5dBm; BER_1bit_real_9_5dBm; BER_1bit_real_10_5dBm];
% 
% BitErrorRate_qq_results_5dBm = [BitErrorRate_qq_1_5dBm; BitErrorRate_qq_2_5dBm; BitErrorRate_qq_3_5dBm; BitErrorRate_qq_4_5dBm; BitErrorRate_qq_5_5dBm; BitErrorRate_qq_6_5dBm; BitErrorRate_qq_7_5dBm; BitErrorRate_qq_8_5dBm; BitErrorRate_qq_9_5dBm; BitErrorRate_qq_10_5dBm];
% 
% BitErrorRate_q_real_Cvariation_results_5dBm = [BitErrorRate_q_real_Cvariation_1_5dBm; BitErrorRate_q_real_Cvariation_2_5dBm; BitErrorRate_q_real_Cvariation_3_5dBm; BitErrorRate_q_real_Cvariation_4_5dBm; BitErrorRate_q_real_Cvariation_5_5dBm; BitErrorRate_q_real_Cvariation_6_5dBm; BitErrorRate_q_real_Cvariation_7_5dBm; BitErrorRate_q_real_Cvariation_8_5dBm; BitErrorRate_q_real_Cvariation_9_5dBm; BitErrorRate_q_real_Cvariation_10_5dBm];
% 
% BitErrorRate_q_real_Lvariation_results_5dBm = [BitErrorRate_q_real_Lvariation_1_5dBm; BitErrorRate_q_real_Lvariation_2_5dBm; BitErrorRate_q_real_Lvariation_3_5dBm; BitErrorRate_q_real_Lvariation_4_5dBm; BitErrorRate_q_real_Lvariation_5_5dBm; BitErrorRate_q_real_Lvariation_6_5dBm; BitErrorRate_q_real_Lvariation_7_5dBm; BitErrorRate_q_real_Lvariation_8_5dBm; BitErrorRate_q_real_Lvariation_9_5dBm; BitErrorRate_q_real_Lvariation_10_5dBm];
% 
% BitErrorRate_q_real_Rvariation_results_5dBm = [BitErrorRate_q_real_Rvariation_1_5dBm; BitErrorRate_q_real_Rvariation_2_5dBm; BitErrorRate_q_real_Rvariation_3_5dBm; BitErrorRate_q_real_Rvariation_4_5dBm; BitErrorRate_q_real_Rvariation_5_5dBm; BitErrorRate_q_real_Rvariation_6_5dBm; BitErrorRate_q_real_Rvariation_7_5dBm; BitErrorRate_q_real_Rvariation_8_5dBm; BitErrorRate_q_real_Rvariation_9_5dBm; BitErrorRate_q_real_Rvariation_10_5dBm];
% 
% BitErrorRate_SISO_mean_5dBm = mean(BitErrorRate_SISO_results_5dBm);
% BitErrorRate_mean_5dBm = mean(BitErrorRate_results_5dBm);
% BitErrorRate_q_mean_5dBm = mean(BitErrorRate_q_results_5dBm);
% BER_1bit_real_mean_5dBm = mean(BER_1bit_real_results_5dBm);
% BitErrorRate_qq_mean_5dBm = mean(BitErrorRate_qq_results_5dBm);
% BitErrorRate_q_real_Cvariation_mean_5dBm = mean(BitErrorRate_q_real_Cvariation_results_5dBm);
% BitErrorRate_q_real_Lvariation_mean_5dBm = mean(BitErrorRate_q_real_Lvariation_results_5dBm);
% BitErrorRate_q_real_Rvariation_mean_5dBm = mean(BitErrorRate_q_real_Rvariation_results_5dBm);
% 
% BitErrorRate_SISO_var_5dBm = var(BitErrorRate_SISO_results_5dBm);
% BitErrorRate_var_5dBm = var(BitErrorRate_results_5dBm);
% BitErrorRate_q_var_5dBm = var(BitErrorRate_q_results_5dBm);
% BER_1bit_real_var_5dBm = var(BER_1bit_real_results_5dBm);
% BitErrorRate_qq_var_5dBm = var(BitErrorRate_qq_results_5dBm);
% BitErrorRate_q_real_Cvariation_var_5dBm = var(BitErrorRate_q_real_Cvariation_results_5dBm);
% BitErrorRate_q_real_Lvariation_var_5dBm = var(BitErrorRate_q_real_Lvariation_results_5dBm);
% BitErrorRate_q_real_Rvariation_var_5dBm = var(BitErrorRate_q_real_Rvariation_results_5dBm);
% 
% %% 10 dBm
% BitErrorRate_SISO_results_10dBm = [BitErrorRate_SISO_1_10dBm; BitErrorRate_SISO_2_10dBm; BitErrorRate_SISO_3_10dBm; BitErrorRate_SISO_4_10dBm; BitErrorRate_SISO_5_10dBm; BitErrorRate_SISO_6_10dBm; BitErrorRate_SISO_7_10dBm; BitErrorRate_SISO_8_10dBm; BitErrorRate_SISO_9_10dBm; BitErrorRate_SISO_10_10dBm];
% 
% BitErrorRate_results_10dBm = [BitErrorRate_1_10dBm; BitErrorRate_2_10dBm; BitErrorRate_3_10dBm; BitErrorRate_4_10dBm; BitErrorRate_5_10dBm; BitErrorRate_6_10dBm; BitErrorRate_7_10dBm; BitErrorRate_8_10dBm; BitErrorRate_9_10dBm; BitErrorRate_10_10dBm];
% 
% BitErrorRate_q_results_10dBm = [BitErrorRate_q_1_10dBm; BitErrorRate_q_2_10dBm; BitErrorRate_q_3_10dBm; BitErrorRate_q_4_10dBm; BitErrorRate_q_5_10dBm; BitErrorRate_q_6_10dBm; BitErrorRate_q_7_10dBm; BitErrorRate_q_8_10dBm; BitErrorRate_q_9_10dBm; BitErrorRate_q_10_10dBm];
% 
% BER_1bit_real_results_10dBm = [BER_1bit_real_1_10dBm; BER_1bit_real_2_10dBm; BER_1bit_real_3_10dBm; BER_1bit_real_4_10dBm; BER_1bit_real_5_10dBm; BER_1bit_real_6_10dBm; BER_1bit_real_7_10dBm; BER_1bit_real_8_10dBm; BER_1bit_real_9_10dBm; BER_1bit_real_10_10dBm];
% 
% BitErrorRate_qq_results_10dBm = [BitErrorRate_qq_1_10dBm; BitErrorRate_qq_2_10dBm; BitErrorRate_qq_3_10dBm; BitErrorRate_qq_4_10dBm; BitErrorRate_qq_5_10dBm; BitErrorRate_qq_6_10dBm; BitErrorRate_qq_7_10dBm; BitErrorRate_qq_8_10dBm; BitErrorRate_qq_9_10dBm; BitErrorRate_qq_10_10dBm];
% 
% BitErrorRate_q_real_Cvariation_results_10dBm = [BitErrorRate_q_real_Cvariation_1_10dBm; BitErrorRate_q_real_Cvariation_2_10dBm; BitErrorRate_q_real_Cvariation_3_10dBm; BitErrorRate_q_real_Cvariation_4_10dBm; BitErrorRate_q_real_Cvariation_5_10dBm; BitErrorRate_q_real_Cvariation_6_10dBm; BitErrorRate_q_real_Cvariation_7_10dBm; BitErrorRate_q_real_Cvariation_8_10dBm; BitErrorRate_q_real_Cvariation_9_10dBm; BitErrorRate_q_real_Cvariation_10_10dBm];
% 
% BitErrorRate_q_real_Lvariation_results_10dBm = [BitErrorRate_q_real_Lvariation_1_10dBm; BitErrorRate_q_real_Lvariation_2_10dBm; BitErrorRate_q_real_Lvariation_3_10dBm; BitErrorRate_q_real_Lvariation_4_10dBm; BitErrorRate_q_real_Lvariation_5_10dBm; BitErrorRate_q_real_Lvariation_6_10dBm; BitErrorRate_q_real_Lvariation_7_10dBm; BitErrorRate_q_real_Lvariation_8_10dBm; BitErrorRate_q_real_Lvariation_9_10dBm; BitErrorRate_q_real_Lvariation_10_10dBm];
% 
% BitErrorRate_q_real_Rvariation_results_10dBm = [BitErrorRate_q_real_Rvariation_1_10dBm; BitErrorRate_q_real_Rvariation_2_10dBm; BitErrorRate_q_real_Rvariation_3_10dBm; BitErrorRate_q_real_Rvariation_4_10dBm; BitErrorRate_q_real_Rvariation_5_10dBm; BitErrorRate_q_real_Rvariation_6_10dBm; BitErrorRate_q_real_Rvariation_7_10dBm; BitErrorRate_q_real_Rvariation_8_10dBm; BitErrorRate_q_real_Rvariation_9_10dBm; BitErrorRate_q_real_Rvariation_10_10dBm];
% 
% BitErrorRate_SISO_mean_10dBm = mean(BitErrorRate_SISO_results_10dBm);
% BitErrorRate_mean_10dBm = mean(BitErrorRate_results_10dBm);
% BitErrorRate_q_mean_10dBm = mean(BitErrorRate_q_results_10dBm);
% BER_1bit_real_mean_10dBm = mean(BER_1bit_real_results_10dBm);
% BitErrorRate_qq_mean_10dBm = mean(BitErrorRate_qq_results_10dBm);
% BitErrorRate_q_real_Cvariation_mean_10dBm = mean(BitErrorRate_q_real_Cvariation_results_10dBm);
% BitErrorRate_q_real_Lvariation_mean_10dBm = mean(BitErrorRate_q_real_Lvariation_results_10dBm);
% BitErrorRate_q_real_Rvariation_mean_10dBm = mean(BitErrorRate_q_real_Rvariation_results_10dBm);
% 
% BitErrorRate_SISO_var_10dBm = var(BitErrorRate_SISO_results_10dBm);
% BitErrorRate_var_10dBm = var(BitErrorRate_results_10dBm);
% BitErrorRate_q_var_10dBm = var(BitErrorRate_q_results_10dBm);
% BER_1bit_real_var_10dBm = var(BER_1bit_real_results_10dBm);
% BitErrorRate_qq_var_10dBm = var(BitErrorRate_qq_results_10dBm);
% BitErrorRate_q_real_Cvariation_var_10dBm = var(BitErrorRate_q_real_Cvariation_results_10dBm);
% BitErrorRate_q_real_Lvariation_var_10dBm = var(BitErrorRate_q_real_Lvariation_results_10dBm);
% BitErrorRate_q_real_Rvariation_var_10dBm = var(BitErrorRate_q_real_Rvariation_results_10dBm);
% %% Creare il grafico a barre
% medie_0dBm = [BitErrorRate_SISO_mean_0dBm,BitErrorRate_mean_0dBm,BitErrorRate_qq_mean_0dBm,BitErrorRate_q_mean_0dBm,BER_1bit_real_mean_0dBm];
% varianze_0dBm = [BitErrorRate_SISO_var_0dBm,BitErrorRate_var_0dBm,BitErrorRate_qq_var_0dBm,BitErrorRate_q_var_0dBm,BER_1bit_real_var_0dBm];
% 
% figure;
% hold on;
% bar(medie_0dBm, 'FaceColor', [0.4 0.6 0.8]); % Cambia il colore delle barre
% errorbar(1:5, medie_0dBm, varianze_0dBm, 'k', 'LineWidth', 2, 'LineStyle', 'none'); % Cambia colore e larghezza delle barre di errore
% hold off;
% 
% % Etichettare gli assi
% xlabel('Simulated scenario [3.5 GHz]');
% ylabel('BER [%]');
% title('Mean and variance at 0 dBm');
% xticks([1 2 3 4 5]);
% xticklabels({'Without RIS', 'Continuous RIS', '2-bits quantized', '1-bit quantized',['real-' ...
%     ' 1-bit quantized']});
% 
% % Aggiungere una leggenda
% legend({'mean', 'variance'});
% ax = gca;
% ax.FontSize = 18;
% 
% % 5 dBm
% medie_5dBm = [BitErrorRate_SISO_mean_5dBm,BitErrorRate_mean_5dBm,BitErrorRate_qq_mean_5dBm,BitErrorRate_q_mean_5dBm,BER_1bit_real_mean_5dBm];
% varianze_5dBm = [BitErrorRate_SISO_var_5dBm,BitErrorRate_var_5dBm,BitErrorRate_qq_var_5dBm,BitErrorRate_q_var_5dBm,BER_1bit_real_var_5dBm];
% 
% figure;
% hold on;
% bar(medie_5dBm, 'FaceColor', [0.4 0.6 0.8]); % Cambia il colore delle barre
% errorbar(1:5, medie_5dBm, varianze_5dBm, 'k', 'LineWidth', 2, 'LineStyle', 'none'); % Cambia colore e larghezza delle barre di errore
% hold off;
% 
% % Etichettare gli assi
% xlabel('Simulated scenario [3.5 GHz]');
% ylabel('BER [%]');
% title('Mean and variance at 5 dBm');
% xticks([1 2 3 4 5]);
% xticklabels({'Without RIS', 'Continuous RIS', '2-bits quantized', '1-bit quantized',['real-' ...
%     ' 1-bit quantized']});
% 
% % Aggiungere una leggenda
% legend({'mean', 'variance'});
% ax = gca;
% ax.FontSize = 18;
% 
% % 10 dBm
% medie_10dBm = [BitErrorRate_SISO_mean_10dBm,BitErrorRate_mean_10dBm,BitErrorRate_qq_mean_10dBm,BitErrorRate_q_mean_10dBm,BER_1bit_real_mean_10dBm];
% varianze_10dBm = [BitErrorRate_SISO_var_10dBm,BitErrorRate_var_10dBm,BitErrorRate_qq_var_10dBm,BitErrorRate_q_var_10dBm,BER_1bit_real_var_10dBm];
% 
% figure;
% hold on;
% bar(medie_10dBm, 'FaceColor', [0.4 0.6 0.8]); % Cambia il colore delle barre
% errorbar(1:5, medie_10dBm, varianze_10dBm, 'k', 'LineWidth', 2, 'LineStyle', 'none'); % Cambia colore e larghezza delle barre di errore
% hold off;
% 
% % Etichettare gli assi
% xlabel('Simulated scenario [3.5 GHz]');
% ylabel('BER [%]');
% title('Mean and variance at 10 dBm');
% xticks([1 2 3 4 5]);
% xticklabels({'Without RIS', 'Continuous RIS', '2-bits quantized', '1-bit quantized',['real-' ...
%     ' 1-bit quantized']});
% 
% % Aggiungere una leggenda
% legend({'mean', 'variance'});
% ax = gca;
% ax.FontSize = 18;
% %%
% % save('BER_SISO_mean.mat', 'BitErrorRate_SISO_mean');
% % save('BER_continuous_mean.mat', 'BitErrorRate_mean');
% % save('BER_quantized_mean.mat', 'BitErrorRate_q_mean');
% % save('BER_Realquantized_mean.mat', 'BER_1bit_real_mean');
% % save('BER_Real2bitsquantized_mean.mat', 'BitErrorRate_qq_mean');
% % save('BER_Cvariation_mean.mat', 'BitErrorRate_q_real_Cvariation_mean');
% % save('BER_Lvariation_mean.mat', 'BitErrorRate_q_real_Lvariation_mean');
% % save('BER_Rvariation_mean.mat', 'BitErrorRate_q_real_Rvariation_mean');
% % 
% % save('BER_SISO_var.mat', 'BitErrorRate_SISO_var');
% % save('BER_continuous_var.mat', 'BitErrorRate_var');
% % save('BER_quantized_var.mat', 'BitErrorRate_q_var');
% % save('BER_Realquantized_var.mat', 'BER_1bit_real_var');
% % save('BER_Real2bitsquantized_var.mat', 'BitErrorRate_qq_var');
% % save('BER_Cvariation_var.mat', 'BitErrorRate_q_real_Cvariation_var');
% % save('BER_Lvariation_var.mat', 'BitErrorRate_q_real_Lvariation_var');
% % save('BER_Rvariation_var.mat', 'BitErrorRate_q_real_Rvariation_var');
% %%
% SimulatedScenario = {'Without RIS','Continuous phase','2-bits quantized','1-bit quantized','real 1-bit quantized'};
% figure, boxplot([BitErrorRate_SISO_results_0dBm,BitErrorRate_results_0dBm,BitErrorRate_qq_results_0dBm,BitErrorRate_q_results_0dBm,BER_1bit_real_results_0dBm],SimulatedScenario);
% ax = gca;
% ax.FontSize = 18; grid on, axis tight;
% xlabel('Simulated scenario [3.5 GHz]'); ylabel('BER [%]');
% title('Distribution of BER at 0 dBm');
% 
% figure, boxplot([BitErrorRate_SISO_results_5dBm,BitErrorRate_results_5dBm,BitErrorRate_qq_results_5dBm,BitErrorRate_q_results_5dBm,BER_1bit_real_results_5dBm],SimulatedScenario);
% ax = gca;
% ax.FontSize = 18; grid on, axis tight;
% xlabel('Simulated scenario [3.5 GHz]'); ylabel('BER [%]');
% title('Distribution of BER at 5 dBm');
% 
% figure, boxplot([BitErrorRate_SISO_results_10dBm,BitErrorRate_results_10dBm,BitErrorRate_qq_results_10dBm,BitErrorRate_q_results_10dBm,BER_1bit_real_results_10dBm],SimulatedScenario);
% ax = gca;
% ax.FontSize = 18; grid on, axis tight;
% xlabel('Simulated scenario [3.5 GHz]'); ylabel('BER [%]');
% title('Distribution of BER at 10 dBm');
% 
% %% display of room
% xMax = 7; yMax = 6; zMax = 4;
% 
% figure;
% RX_loc(1) = -RX_loc(1);
% plot3(TX_loc(1),TX_loc(2),TX_loc(3),'k^','LineWidth',3);grid on;hold on;
% plot3(RX_loc(1),RX_loc(2),RX_loc(3),'k^','LineWidth',3);
% x1_obs = 3; x2_obs = xMax; 
% y1_obs = 3; y2_obs = 3.2;
% z1_obs = 0; z2_obs = zMax;
% % for pp = 1: NN
% %     plot3(xunit(pp),yunit(pp),RIS_loc(3),'x','Color','r');
% %     %text(xunit(pp),yunit(pp),RIS_loc(3), 'Rx','FontSize',14);
% % end
% %plot3(ones(1,N_points)*RX_loc(1),y_near,z_near,'x','Color','r');
% %plot3(xunit,yunit,ones(1,NN)*RIS_loc(3),'LineWidth',3,'Color','b');
% %text(1.3,1,'Circular Path of Rx','Color','blue','FontSize',14);
% plot3(RIS_loc(1),RIS_loc(2),RIS_loc(3),'kpentagram','LineWidth',3)
% xlabel('x direction [m]');ylabel('y direction [m]');zlabel('z direction [m]');
% text(TX_loc(1),TX_loc(2),TX_loc(3),'  Tx','FontSize',24);
% text(RX_loc(1),RX_loc(2),RX_loc(3),'  Rx','FontSize',24);
% text(RIS_loc(1),RIS_loc(2),RIS_loc(3),'  RIS','FontSize',24);
% axis([0 xMax 0 yMax 0 zMax]);
% xx1 = x1_obs*ones(1000); yy1 = y1_obs*ones(1000); zz1 = linspace(z1_obs,z2_obs,1000);
% xx2 = x1_obs*ones(1000); yy2 = y2_obs*ones(1000); zz2 = linspace(z1_obs,z2_obs,1000);
% xx3 = x2_obs*ones(1000); yy3 = y1_obs*ones(1000); zz3 = linspace(z1_obs,z2_obs,1000);
% xx4 = x2_obs*ones(1000); yy4 = y2_obs*ones(1000); zz4 = linspace(z1_obs,z2_obs,1000);
% 
% plot3(xx1,yy1,zz1,'r','LineWidth',3); plot3(xx2,yy2,zz2,'r','LineWidth',3); plot3(xx3,yy3,zz3,'r','LineWidth',3); plot3(xx4,yy4,zz4,'r','LineWidth',3);
% xx11 = linspace(x1_obs,x2_obs,1000); yy11 = y1_obs*ones(1000); zz11 = z1_obs*ones(1000);
% xx22 = linspace(x1_obs,x2_obs,1000); yy22 = y2_obs*ones(1000); zz22 = z1_obs*ones(1000);
% xx33 = linspace(x1_obs,x2_obs,1000); yy33 = y1_obs*ones(1000); zz33 = z2_obs*ones(1000);
% xx44 = linspace(x1_obs,x2_obs,1000); yy44 = y2_obs*ones(1000); zz44 = z2_obs*ones(1000);
% plot3(xx11,yy11,zz11,'r','LineWidth',3); plot3(xx22,yy22,zz22,'r','LineWidth',3); plot3(xx33,yy33,zz33,'r','LineWidth',3); plot3(xx44,yy44,zz44,'r','LineWidth',3);
% xx111 = x1_obs*ones(1000); yy111 = linspace(y1_obs,y2_obs,1000); zz111 = z1_obs*ones(1000);
% xx222 = x1_obs*ones(1000); yy222 = linspace(y1_obs,y2_obs,1000); zz222 = z2_obs*ones(1000);
% xx333 = x2_obs*ones(1000); yy333 = linspace(y1_obs,y2_obs,1000); zz333 = z1_obs*ones(1000);
% xx444 = x2_obs*ones(1000); yy444 = linspace(y1_obs,y2_obs,1000); zz444 = z2_obs*ones(1000);
% plot3(xx111,yy111,zz111,'r','LineWidth',3); plot3(xx222,yy222,zz222,'r','LineWidth',3); plot3(xx333,yy333,zz333,'r','LineWidth',3); plot3(xx444,yy444,zz444,'r','LineWidth',3);
% 
% hold off;
% %title('Simulated environment');
% ax = gca;
% ax.FontSize = 24;

%%

% refconst = qammod(0:M-1,M,UnitAveragePower=true);
% constellationDiagram = comm.ConstellationDiagram( ...
%     NumInputPorts=5, ...
%     XLimits=[-1.4 1.4], ...
%     YLimits=[-1.4 1.4], ...
%     ReferenceConstellation=refconst, ...
%     ChannelNames={"Tx","Rx_RIS","Rx","1-bit quantized","2-bit quantized"});
% 
% constellationDiagram(gridTx(:),gridRx(:),grid_SISO(:),gridRx_q(:),gridRx_qq(:));

%%
% Pn = -100; %dB
% 
% SignalRx_C = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_Cluster)^2));
% SignalRx_Cq = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_Clusterq)^2));
% SignalRx_Cqq= tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_Clusterqq)^2));
% 
% SignalRx_wC = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_wCluster)^2));
% SignalRx_wCq = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_wClusterq)^2));
% SignalRx_wCqq =tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_wClusterqq)^2));
% 
% SignalRx_imagwC =tx_power_dBm_real+ (10*log10(abs(h_imag_wCluster)^2));
% SignalRx_imagC = tx_power_dBm_real+(10*log10(abs(h_imag_Cluster)^2));
% disp('Received power ');
% disp(['-> Tx-RIS-Rx Received Signal Strength with Cluster = ', num2str(SignalRx_C), ' dBm']);
% disp(['-> Tx-RIS-Rx Received Signal Strength with Clusterand 1 BIT Quantization = ', num2str(SignalRx_Cq), ' dBm']);
% disp(['-> Tx-RIS-Rx Received Signal Strength with Cluster 2 BIT Quantization = ', num2str(SignalRx_Cqq), ' dBm']);
% 
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster = ', num2str(SignalRx_wC), ' dBm']);
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster 1 BIT Quantization = ', num2str(SignalRx_wCq), ' dBm']);
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster 2 BIT Quantization = ', num2str(SignalRx_wCqq), ' dBm']);
% 
% disp(['-> Tx-Rx Received Signal Strength with Cluster = ', num2str(SignalRx_imagC), ' dBm']);
% disp(['-> Tx-Rx Received Signal Strength without Cluster = ', num2str(SignalRx_imagwC), ' dBm']);
%%
% Pn = -100;
% SNR_C = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_Cluster)^2))-Pn;
% SNR_Cq = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_Cluster_q)^2))-Pn;
% SNR_Cqq= tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_Cluster_qq)^2))-Pn;
% 
% SNR_wC = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_wCluster)^2))-Pn;
% SNR_wCq = tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_wCluster_q)^2))-Pn;
% SNR_wCqq =tx_power_Corr_dBm+(10*log10(abs(Tot_Channel_wCluster_qq)^2))-Pn;
% 
% SNR_imagwC =tx_power_dBm_real+ (10*log10(abs(h_SISO_LOS_wp)^2))-Pn;
% SNR_imagC = tx_power_dBm_real+(10*log10(abs(h_SISO_wp)^2))-Pn;
% disp('Signal Noise Ratio with Pn = -100 dBm ');
% disp(['-> Tx-RIS-Rx Received Signal Strength with Cluster = ', num2str(SNR_C), ' dB']);
% disp(['-> Tx-RIS-Rx Received Signal Strength with Clusterand 1 BIT Quantization = ', num2str(SNR_Cq), ' dB']);
% disp(['-> Tx-RIS-Rx Received Signal Strength with Cluster 2 BIT Quantization = ', num2str(SNR_Cqq), ' dB']);
% 
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster = ', num2str(SNR_wC), ' dB']);
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster 1 BIT Quantization = ', num2str(SNR_wCq), ' dB']);
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster 2 BIT Quantization = ', num2str(SNR_wCqq), ' dB']);
% 
% disp(['-> Tx-Rx Received Signal Strength with Cluster = ', num2str(SNR_imagC), ' dB']);
% disp(['-> Tx-Rx Received Signal Strength without Cluster = ', num2str(SNR_imagwC), ' dB']);
% 
% R_imagwC = floor((mean(log2(1+SNR_imagwC))));
% R_imagC = floor((mean(log2(1+SNR_imagC))));
% R_C = floor((mean(log2(1+SNR_C))));
% R_Cq = floor((mean(log2(1+SNR_Cq))));
% R_Cqq = floor((mean(log2(1+SNR_Cqq))));
% R_wC = floor((mean(log2(1+SNR_wC))));
% R_wCq = floor((mean(log2(1+SNR_wCq))));
% R_wCqq = floor(mean(log2(1+SNR_wCqq)));
% 
% % R_imagwC = floor((mean(log2(1+(tx_power_dBm_real+ (10*log10(abs(h_SISO_LOS_wp)^2))-Pn)))));
% % R_imagC = floor((mean(log2(1+(tx_power_dBm_real+ (10*log10(abs(h_SISO_wp)^2))-Pn)))));
% % R_C = floor(abs((mean(log2(1+(tx_power_Corr_dBm+(20*log10(abs(mean(transpose(g_wp)) *  mean(h_Cluster))^2))-Pn))))));
% % R_Cq = floor(abs((mean(log2(1+(tx_power_Corr_dBm+(10*log10(abs(mean(transpose(g_wp_q)) * mean(h_Cluster))^2))-Pn))))));
% % R_Cqq = floor(abs((mean(log2(1+(tx_power_Corr_dBm+(10*log10(abs(mean(transpose(g_wp_qq)) * mean(h_Cluster))^2))-Pn))))));
% % R_wC = floor(abs((mean(log2(1+(tx_power_Corr_dBm+(10*log10(abs(mean(transpose(g_wp)) * mean(h_wCluster))^2))-Pn))))));
% % R_wCq = floor(abs((mean(log2(1+(tx_power_Corr_dBm+(10*log10(abs(mean(transpose(g_wp_q)) * mean(h_wCluster))^2))-Pn))))));
% % R_wCqq = floor(abs((mean(log2(1+(tx_power_Corr_dBm+(10*log10(abs(mean(transpose(g_wp_qq)) * mean(h_wCluster))^2))-Pn))))));
% 
% disp('Ergodic Achievable rate');
% disp(['-> Tx-RIS-Rx Received Signal Strength with Cluster = ', num2str(R_C), ' bits/s/Hz']);
% disp(['-> Tx-RIS-Rx Received Signal Strength with Clusterand 1 BIT Quantization = ', num2str(R_Cq), ' bits/s/Hz']);
% disp(['-> Tx-RIS-Rx Received Signal Strength with Cluster 2 BIT Quantization = ', num2str(R_Cqq), ' bits/s/Hz']);
% 
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster = ', num2str(R_wC), ' bits/s/Hz']);
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster 1 BIT Quantization = ', num2str(R_wCq), ' bits/s/Hz']);
% disp(['-> Tx-RIS-Rx Received Signal Strength without Cluster 2 BIT Quantization = ', num2str(R_wCqq), ' bits/s/Hz']);
% 
% disp(['-> Tx-Rx Received Signal Strength with Cluster = ', num2str(R_imagC), ' bits/s/Hz']);
% disp(['-> Tx-Rx Received Signal Strength without Cluster = ', num2str(R_imagwC), ' bits/s/Hz']);
% 
% %% 
% %creare una tabella in cui inserisco le 20 posizioni di test e mettiamo in
% %una colonna la banda, nella seconda l'angolo min, nella terza l'angolo
% %max, nella quarta il valore effettivo dell'angolo di ricezione. 
% varType = ["double","double","double","double"];
% varNames = ["Iteration Number", "Bit Error Rate", "Bit Error Rate 1 BIT", "Bit Error Rate 2 BIT"];
% T = table('Size',[20,4],'VariableTypes',varType,'VariableNames',varNames);
% T{:,1} = linspace(1,20,20)';
% T{:,2} = BitErrorRate_wprx'; T{:,3} = BitErrorRate_wprxq'; T{:,4} = BitErrorRate_wprxqq';
% T
% %% Integration of Tw Power in the model
% %Per calcolare la potenza in ricezione espressa in dBm conoscendo la potenza in trasmissione
% % espressa in dBm e la funzione di trasferimento del canale, è necessario considerare il guadagno
% % o l'attenuazione introdotti dal canale.
% % La potenza in ricezione può essere calcolata utilizzando la seguente formula:
% %P_rx(dBm) = P_tx(dBm) + G_channel(dB)
% %in which
% %P_rx(dBm) = received power in dBm
% %P_tx(dBm) = transmitted power in dBm
% %G_channel(dB) = gain or attenuation of the channel in dB
% %G_channel(dB) = 10log10(|H(f)|^2)
% %with |H(f)| transfer function of the channel at frequency f
% 
% %TOT_CHANNEL = fft(Tot_Channel_wp1); %Transfer function of channel
% Pw_dBm_Cluster = 10*log10(abs(Tot_Channel_Cluster).^2);
% Pw_dBm_Clusterq = 10*log10(abs(Tot_Channel_Clusterq).^2);
% Pw_dBm_Clusterqq = 10*log10(abs(Tot_Channel_Clusterqq).^2);
% Pw_dBm_wCluster = 10*log10(abs(Tot_Channel_wCluster).^2);
% Pw_dBm_wClusterq = 10*log10(abs(Tot_Channel_wClusterq).^2);
% Pw_dBm_wClusterqq = 10*log10(abs(Tot_Channel_wClusterqq).^2);
% Pw_dBm_imagCluster = 10*log10(abs(h_SISO_wp_imagCluster).^2);
% Pw_dBm_imagwCluster = 10*log10(abs(h_SISO_wp_imagwCluster).^2);
% 
% %Pw_dBm_H = 10*log10(abs(TOT_CHANNEL).^2); %Power associated to the channel (pag. 193 BOOK -> Teoria dei segnali)
% 
% Pw_dBm_rx_Cluster = tx_power_Corr_dBm + Pw_dBm_Cluster;
% Pw_dBm_rx_Clusterq = tx_power_Corr_dBm + Pw_dBm_Clusterq;
% Pw_dBm_rx_Clusterqq = tx_power_Corr_dBm + Pw_dBm_Clusterqq;
% Pw_dBm_rx_wCluster = tx_power_Corr_dBm + Pw_dBm_wCluster;
% Pw_dBm_rx_wClusterq = tx_power_Corr_dBm + Pw_dBm_wClusterq;
% Pw_dBm_rx_wClusterqq = tx_power_Corr_dBm + Pw_dBm_wClusterqq;
% Pw_dBm_rx_imagCluster = tx_power_Corr_dBm + Pw_dBm_imagCluster;
% Pw_dBm_rx_imagwCluster = tx_power_Corr_dBm + Pw_dBm_imagwCluster;
% 
% disp('Received power considering transmitted power');
% disp(['Cluster and continuous phase = ' , num2str(Pw_dBm_rx_Cluster),' dBm']);
% disp(['Cluster and 1 bit quantized phase = ' , num2str(Pw_dBm_rx_Clusterq),' dBm']);
% disp(['Cluster and 2 bit quantized phase = ' , num2str(Pw_dBm_rx_Clusterqq),' dBm']);
% disp(['Without cluster and continuous phase = ' , num2str(Pw_dBm_rx_wCluster),' dBm']);
% disp(['Without cluster and 1 bit quantized phase = ' , num2str(Pw_dBm_rx_wClusterq),' dBm']);
% disp(['Without cluster and 2 bit quantized phase = ' , num2str(Pw_dBm_rx_wClusterqq),' dBm']);
% disp(['Tx-Rx with cluster = ', num2str(Pw_dBm_rx_imagCluster), ' dBm']);
% disp(['Tx-Rx without cluster = ', num2str(Pw_dBm_rx_imagwCluster), ' dBm']);
% 
% %%
% function [figureh, axesh] = get_figure_axes (fontsize, equalflag)
% figureh = figure('Color', [1 1 1]);
% axesh = axes('Parent',figureh);
%     if equalflag
%         set(axesh, 'DataAspectRatio', [1 1 1], 'FontSize', fontsize, 'FontWeight', 'bold',...
%             'LineWidth', 2);
%     else
%         set(axesh, 'FontSize', 13, 'FontWeight', 'bold','LineWidth', 2);
%     end
% 
% end
% 
% 
% 
% %% Selection of corresponding S-parameters
% 
% 
% 
% %%
% 
% function MultipleDropdownMenus(min_f,max_f)
%     % Create the windows
%     fig = figure('Position', [0, 0, 600, 300], 'Name', 'Circuit parameters');
%     % Creare etichette per le caselle di testo
% 
%     % Define options 
%     uicontrol('Style', 'text', 'Position', [0, 250, 200, 25],'String','Frequency value [GHz] : ');
%     edit1 = uicontrol('Style', 'edit', 'Position', [170, 250, 50, 25]);
% 
%     options1 = {'L = 0.4 nH', 'L = 0.42 nH', 'L = 0.44 nH','L = 0.45 nH','L = 0.46 nH','L = 0.48 nH','L = 0.5 nH'};
%     options2 = {'R = 0.5 Ohm', 'R = 0.54 Ohm', 'R = 0.58 Ohm', 'R = 0.6 Ohm','R = 0.62 Ohm', 'R = 0.66 Ohm', 'R = 0.7 Ohm'};
%     options3 = {'C = 0.11 pF', 'C = 0.15 pF', 'C = 0.19 pF', 'C = 0.21 pF','C = 0.23 pF', 'C = 0.27 pF', 'C = 0.31 pF'};
% 
%     default_value_L = 'L = 0.45 nH';
%     default_value_R = 'R = 0.6 Ohm';
%     default_value_C = 'C = 0.21 pF';
% 
%     % Trovare l'indice del valore di default nell'elenco delle opzioni
%     default_indexL = find(strcmp(options1, default_value_L));
%     default_indexR = find(strcmp(options2, default_value_R));
%     default_indexC = find(strcmp(options3, default_value_C));
% 
%     uicontrol('Style', 'text', 'Position', [150, 215, 200, 25],'String','Modify one parameter per time','BackgroundColor','red');
% 
% 
%     uicontrol('Style', 'text', 'Position', [0, 175, 200, 25],'String','Inductance value [nH] : ');
%     dropdown1 = uicontrol('Style', 'popupmenu', ...
%                           'String', options1, ...
%                           'Position', [160, 150, 200, 50],'Value',default_indexL);
%                           %'Callback', @dropdown1Callback);
% 
%     uicontrol('Style', 'text', 'Position', [0, 135, 200, 25],'String','Resistance value [Ohm] : ');
%     dropdown2 = uicontrol('Style', 'popupmenu', ...
%                           'String', options2, ...
%                           'Position', [160, 110, 200, 50],'Value',default_indexR);
%                           %'Callback', @dropdown2Callback);
% 
%     uicontrol('Style', 'text', 'Position', [0, 95, 200, 25],'String','Capacitance value [pF] : ');                      
%     dropdown3 = uicontrol('Style', 'popupmenu', ...
%                           'String', options3, ...
%                           'Position', [160, 80, 200, 50],'Value',default_indexC);
%     %'Callback', @dropdown3Callback);
% 
%     % Creare il pulsante
%     button = uicontrol('Style', 'pushbutton', ...
%         'String', 'RUN', ...
%         'Position', [400, 150, 100, 50], ...
%         'Callback', @buttonCallback);
% 
%     % Variabili per memorizzare i valori selezionati
%     selectedValue1 = '';
%     selectedValue2 = '';
%     selectedValue3 = '';
% 
%     % Callback
%     function buttonCallback(~, ~)
%         value1 = str2double(get(edit1,'String'));%str2double(edit1.String);
% 
%         val1 = dropdown1.Value;
%         val2 = dropdown2.Value;
%         val3 = dropdown3.Value;
%         selectedValue1 = options1{val1};
%         selectedValue2 = options2{val2};
%         selectedValue3 = options3{val3};
% 
%         if value1 <  min_f|| value1 > max_f
%             errMess = matlab.lang.correction.AppendArgumentsCorrection('"frequency"');
%             error(errMess, 'Error. Frequency out of range.');
%         else
%             disp(['Work frequency : ', num2str(value1), ' GHz']);
%         end
% 
%         switch selectedValue1
%             case 'L = 0.4 nH'
%                 S_V_L = 0.4;
%             case 'L = 0.42 nH'
%                 S_V_L = 0.42;
%             case 'L = 0.44 nH'
%                 S_V_L = 0.44;
%             case 'L = 0.46 nH'
%                 S_V_L = 0.46;
%             case 'L = 0.48 nH'
%                 S_V_L = 0.46;
%             case 'L = 0.5 nH'
%                 S_V_L = 0.46;
%             otherwise
%                 S_V_L = default_value_L;
%         end
% 
%         switch selectedValue2
%             case 'R = 0.5 Ohm'
%                 S_V_R = 0.5;
%             case 'R = 0.54 Ohm'
%                 S_V_R = 0.54;
%             case 'R = 0.58 Ohm'
%                 S_V_R = 0.58;
%             case 'R = 0.62 Ohm'
%                 S_V_R = 0.62;
%             case 'R = 0.66 Ohm'
%                 S_V_R = 0.66;
%             case 'R = 0.7 Ohm'
%                 S_V_R = 0.7;
%             otherwise
%                 S_V_R = default_value_R;
%         end
% 
%         switch selectedValue3
%             case 'C = 0.11 pF'
%                 S_V_C = 0.11;
%             case 'C = 0.15 pF'
%                 S_V_C = 0.15;
%             case 'C = 0.19 pF'
%                 S_V_C = 0.19;
%             case 'C = 0.23 pF'
%                 S_V_C = 0.23;
%             case 'C = 0.27 pF'
%                 S_V_C = 0.27;
%             case 'C = 0.31 pF'
%                 S_V_C = 0.31;
%             otherwise
%                 S_V_C = default_value_C;
%         end
% 
%         % Visualizza il valore della variabile
% 
%         disp('Varactor diode circuit values : ')
%         disp(['                               -> Inductance value : ', num2str(S_V_L),' nH']);
%         disp(['                               -> Resistance value : ', num2str(S_V_R),' Ohm']);
%         disp(['                               -> Capacitance value: ', num2str(S_V_C),' pF']);
% 
%         assignin('base', 'Inductance',S_V_L);
%         assignin('base', 'Capacitance',S_V_C);
%         assignin('base', 'Resistance',S_V_R);
%         assignin('base', 'WorkFrequency',value1);
%     end
% end

    