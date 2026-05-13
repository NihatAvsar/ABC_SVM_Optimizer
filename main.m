%%clear; clc; close all
%% Veri hazırlama bölümü

data_diabet = table2array(diabetes);   % diabetes tablosunu sayısal diziye çevirir

[Egitim, Egitimc, Test, Testc] = orneklem(data_diabet);  
% orneklem fonksiyonu veri setini eğitim ve test olarak böler
% Egitim  -> Eğitim verilerinin giriş özellikleri
% Egitimc -> Eğitim verilerinin sınıf/etiket değerleri
% Test    -> Test verilerinin giriş özellikleri
% Testc   -> Test verilerinin gerçek sınıf/etiket değerleri

%% ABC algoritması ile SVM hiperparametre optimizasyonu

[bestParams, bestCVError, curve] = SVM_ABC(Egitim, Egitimc);  
% SVM_ABC fonksiyonu ABC algoritmasını kullanarak en iyi SVM hiperparametrelerini bulur
% bestParams  -> Bulunan en iyi hiperparametreleri tutar
% bestCVError -> En iyi çapraz doğrulama hata değerini tutar
% curve       -> Her iterasyondaki en iyi hata değerlerini tutar

%% En iyi hiperparametrelerle final SVM modelini oluşturma

classificationSVM = fitcsvm( ...                    % SVM sınıflandırma modelini eğitir
    Egitim, ...                                      % Eğitim verilerinin özellikleri modele verilir
    Egitimc, ...                                     % Eğitim verilerinin sınıf etiketleri modele verilir
    'KernelFunction', 'gaussian', ...                % SVM kernel fonksiyonu olarak Gaussian/RBF kernel seçilir
    'KernelScale', bestParams.KernelScale, ...       % ABC ile bulunan en iyi KernelScale değeri kullanılır
    'BoxConstraint', bestParams.BoxConstraint, ...   % ABC ile bulunan en iyi BoxConstraint değeri kullanılır
    'Standardize', bestParams.Standardize, ...       % ABC ile bulunan standardizasyon durumu kullanılır
    'ClassNames', [0;1]);                            % Sınıf etiketlerinin 0 ve 1 olduğu belirtilir

%% Test verisi üzerinde tahmin yapma

Test_tahmin_SVM = predict(classificationSVM, Test);  
% Eğitilen SVM modeli kullanılarak test verilerinin sınıfları tahmin edilir

%% Test doğruluğunu hesaplama

dogruluk = mean(Test_tahmin_SVM == Testc);  
% Tahmin edilen sınıflar ile gerçek sınıflar karşılaştırılır
% Doğru tahmin oranı hesaplanır

%% Sonuçları ekrana yazdırma

fprintf('En iyi CV hatasi      : %.6f\n', bestCVError);  
% ABC sonucunda bulunan en düşük çapraz doğrulama hatasını ekrana yazdırır

fprintf('En iyi KernelScale    : %.6f\n', bestParams.KernelScale);  
% ABC algoritmasının bulduğu en iyi KernelScale değerini ekrana yazdırır

fprintf('En iyi BoxConstraint  : %.6f\n', bestParams.BoxConstraint);  
% ABC algoritmasının bulduğu en iyi BoxConstraint değerini ekrana yazdırır

fprintf('En iyi Standardize    : %d\n', bestParams.Standardize);  
% ABC algoritmasının standardizasyon kullanılıp kullanılmayacağını belirleyen değerini yazdırır

fprintf('Test dogrulugu        : %.6f\n', dogruluk);  
% Final SVM modelinin test verisi üzerindeki doğruluğunu ekrana yazdırır

%% ABC yakınsama eğrisini çizdirme

figure;                                % Yeni bir grafik penceresi açar

plot(curve, 'LineWidth', 2);           % ABC algoritmasının iterasyonlara göre en iyi hata değerini çizer

grid on;                               % Grafiğe ızgara ekler

xlabel('Iterasyon');                   % X ekseninin adını Iterasyon yapar

ylabel('En iyi CV hatasi');            % Y ekseninin adını En iyi CV hatası yapar

title('ABC - Yakinama Egrisi');        % Grafiğe başlık ekler

%% Karışıklık matrisini çizdirme

figure;                                % Yeni bir grafik penceresi açar

confusionchart(Testc, Test_tahmin_SVM); 
% Gerçek test sınıfları ile tahmin edilen sınıfları karşılaştırarak karışıklık matrisi oluşturur

title('SVM - Test Karisiklik Matrisi'); 
% Karışıklık matrisi grafiğine başlık ekler