function [bestParams, bestCost, curve] = SVM_ABC(Egitim, Egitimc)
% Bu fonksiyon ABC algoritması ile SVM hiperparametrelerini optimize eder
% Girdi:
% Egitim  -> Eğitim veri özellikleri
% Egitimc -> Eğitim veri sınıfları
% Çıktı:
% bestParams -> En iyi SVM hiperparametreleri
% bestCost   -> En düşük çapraz doğrulama hatası
% curve      -> Her iterasyondaki en iyi hata değerleri

    rng('default');                 % Rastgele sayı üretimini sabitler, her çalıştırmada aynı sonuçlara yakın sonuç verir

    % ABC ayarlari
    SN = 20;                        % Besin kaynağı sayısı, yani popülasyondaki çözüm sayısı
    maxCycle = 15;                  % ABC algoritmasının çalışacağı maksimum iterasyon sayısı
    limit = 10;                     % Bir çözüm bu kadar denemede iyileşmezse terk edilir
    D = 3;                          % Optimize edilecek hiperparametre sayısı

    % Arama uzayi
    % x(1) = log10(KernelScale)     % KernelScale değeri logaritmik olarak aranır
    % x(2) = log10(BoxConstraint)   % BoxConstraint değeri logaritmik olarak aranır
    % x(3) = Standardize            % Standardize değeri 0 veya 1 olacak şekilde seçilir

    lb = [-2, -2, 0];               % Alt sınırlar: KernelScale=10^-2, BoxConstraint=10^-2, Standardize=0
    ub = [ 2,  2, 1];               % Üst sınırlar: KernelScale=10^2, BoxConstraint=10^2, Standardize=1

    % Baslangic populasyonu
    Foods = rand(SN, D) .* (ub - lb) + lb;   % Rastgele başlangıç çözümleri oluşturulur
    Costs = zeros(SN,1);                     % Her çözümün hata değerini tutacak dizi oluşturulur
    trial = zeros(SN,1);                     % Her çözümün kaç kez iyileşmediğini tutar

    for i = 1:SN                             % Tüm başlangıç çözümleri için döngü başlatılır
        Costs(i) = objectiveFunction(Foods(i,:), Egitim, Egitimc);  
        % Her çözümün çapraz doğrulama hatası hesaplanır
    end

    [bestCost, bestIndex] = min(Costs);      % En düşük hata değerine sahip çözüm bulunur
    bestSol = Foods(bestIndex,:);            % En iyi çözümün parametreleri saklanır
    curve = zeros(maxCycle,1);               % Her iterasyondaki en iyi hata değerini tutacak dizi oluşturulur

    for iter = 1:maxCycle                    % Ana ABC iterasyon döngüsü başlatılır

        % ---- İşçi Arılar ----
        for i = 1:SN                         % Her besin kaynağı için görevli arı işlemi yapılır
            k = randi(SN);                   % Rastgele başka bir çözüm seçilir

            while k == i                     % Seçilen çözüm kendisiyle aynıysa tekrar seçim yapılır
                k = randi(SN);               % Farklı bir çözüm seçilir
            end

            j = randi(D);                    % Değiştirilecek rastgele hiperparametre boyutu seçilir
            phi = -1 + 2*rand;               % -1 ile 1 arasında rastgele katsayı üretilir

            candidate = Foods(i,:);          % Mevcut çözüm aday çözüm olarak kopyalanır

            candidate(j) = Foods(i,j) + phi * (Foods(i,j) - Foods(k,j));  
            % ABC komşuluk formülü ile aday çözümün seçilen parametresi güncellenir

            candidate = max(candidate, lb);  % Aday çözüm alt sınırın altına düşerse alt sınıra çekilir
            candidate = min(candidate, ub);  % Aday çözüm üst sınırı aşarsa üst sınıra çekilir

            candidateCost = objectiveFunction(candidate, Egitim, Egitimc);  
            % Yeni aday çözümün hata değeri hesaplanır

            if candidateCost < Costs(i)      % Aday çözüm mevcut çözümden daha iyiyse
                Foods(i,:) = candidate;      % Mevcut çözüm aday çözümle değiştirilir
                Costs(i) = candidateCost;    % Hata değeri güncellenir
                trial(i) = 0;                % İyileşme olduğu için deneme sayısı sıfırlanır
            else                             % Aday çözüm daha iyi değilse
                trial(i) = trial(i) + 1;     % İyileşmeme sayısı artırılır
            end
        end

        % ---- Gözlemci Arılar ----
        fitness = 1 ./ (1 + Costs);          % Hata değerleri uygunluk değerine dönüştürülür
        prob = fitness / sum(fitness);       % Her çözüm için seçilme olasılığı hesaplanır

        i = 1;                               % Çözüm indeksi başlatılır
        t = 0;                               % Seçilen izleyici arı sayacı başlatılır

        while t < SN                         % SN kadar izleyici arı işlem yapana kadar döngü sürer
            if rand < prob(i)                % Çözüm, olasılığına göre seçilirse
                t = t + 1;                   % İşlem yapan izleyici arı sayısı artırılır

                k = randi(SN);               % Rastgele başka bir çözüm seçilir

                while k == i                 % Aynı çözüm seçilirse tekrar seçim yapılır
                    k = randi(SN);           % Farklı çözüm seçilir
                end

                j = randi(D);                % Değiştirilecek hiperparametre boyutu seçilir
                phi = -1 + 2*rand;           % -1 ile 1 arasında rastgele katsayı üretilir

                candidate = Foods(i,:);      % Mevcut çözüm aday çözüm olarak kopyalanır

                candidate(j) = Foods(i,j) + phi * (Foods(i,j) - Foods(k,j));  
                % Seçilen parametre ABC komşuluk formülü ile güncellenir

                candidate = max(candidate, lb);  
                % Aday çözüm alt sınırın altına inerse alt sınıra çekilir

                candidate = min(candidate, ub);  
                % Aday çözüm üst sınırı aşarsa üst sınıra çekilir

                candidateCost = objectiveFunction(candidate, Egitim, Egitimc);  
                % Aday çözümün çapraz doğrulama hatası hesaplanır

                if candidateCost < Costs(i)  % Aday çözüm mevcut çözümden iyiyse
                    Foods(i,:) = candidate;  % Mevcut çözüm güncellenir
                    Costs(i) = candidateCost;% Yeni hata değeri kaydedilir
                    trial(i) = 0;            % İyileşme olduğu için trial sıfırlanır
                else                         % Daha iyi çözüm bulunamazsa
                    trial(i) = trial(i) + 1; % Trial değeri artırılır
                end
            end

            i = i + 1;                       % Bir sonraki çözüm indeksine geçilir

            if i > SN                        % Son çözüme gelindiyse
                i = 1;                       % Baştaki çözüme geri dönülür
            end
        end

        % ---- Kaşif Arılar ----
        for i = 1:SN                         % Tüm çözümler kontrol edilir
            if trial(i) >= limit             % Çözüm uzun süre iyileşmediyse terk edilir
                Foods(i,:) = rand(1,D) .* (ub - lb) + lb;  
                % Terk edilen çözüm yerine yeni rastgele çözüm oluşturulur

                Costs(i) = objectiveFunction(Foods(i,:), Egitim, Egitimc);  
                % Yeni çözümün hata değeri hesaplanır

                trial(i) = 0;                % Yeni çözüm için trial sıfırlanır
            end
        end

        % en iyi cozum guncelle
        [currentBestCost, currentBestIndex] = min(Costs);  
        % O anki popülasyonda en iyi çözüm bulunur

        if currentBestCost < bestCost        % O anki en iyi çözüm genel en iyi çözümden daha iyiyse
            bestCost = currentBestCost;      % Genel en iyi hata değeri güncellenir
            bestSol = Foods(currentBestIndex,:);  
            % Genel en iyi çözüm parametreleri güncellenir
        end

        curve(iter) = bestCost;              % Bu iterasyondaki en iyi hata değeri kaydedilir

        fprintf('Iterasyon %d | En iyi CV hatasi = %.6f\n', iter, bestCost);  
        % İterasyon numarası ve o ana kadarki en iyi hata değeri ekrana yazdırılır
    end

    bestParams = decodeSolution(bestSol);    % En iyi çözüm gerçek SVM parametrelerine dönüştürülür

end


function cost = objectiveFunction(sol, Egitim, Egitimc)
% Bu fonksiyon verilen ABC çözümünü SVM hiperparametrelerine çevirir
% Sonra SVM modeli kurar ve 5 katlı çapraz doğrulama hatasını döndürür

    p = decodeSolution(sol);                 % ABC çözümü gerçek KernelScale, BoxConstraint ve Standardize değerlerine çevrilir

    try                                      % Hata oluşabilecek kod bloğu başlatılır
        mdl = fitcsvm( ...                   % SVM sınıflandırma modeli eğitilir
            Egitim, ...                      % Eğitim özellikleri modele verilir
            Egitimc, ...                     % Eğitim sınıf etiketleri modele verilir
            'KernelFunction', 'gaussian', ...% Gaussian/RBF kernel fonksiyonu kullanılır
            'KernelScale', p.KernelScale, ...% Çözümden gelen KernelScale değeri kullanılır
            'BoxConstraint', p.BoxConstraint,...% Çözümden gelen BoxConstraint değeri kullanılır
            'Standardize', p.Standardize, ...% Çözümden gelen Standardize true/false değeri kullanılır
            'ClassNames', [0;1]);            % Sınıfların 0 ve 1 olduğu belirtilir

        cvmdl = crossval(mdl, 'KFold', 5);   % Model 5 katlı çapraz doğrulamaya sokulur

        cost = kfoldLoss(cvmdl);             % Çapraz doğrulama hata oranı hesaplanır

    catch                                    % Model kurulurken veya doğrulamada hata olursa
        cost = 1;                            % Hatalı çözüm kötü çözüm kabul edilir
    end

end


function p = decodeSolution(sol)
% Bu fonksiyon ABC algoritmasındaki çözüm vektörünü gerçek SVM parametrelerine dönüştürür

    p.KernelScale   = 10^(sol(1));           % log10 uzayındaki değer gerçek KernelScale değerine çevrilir
    p.BoxConstraint = 10^(sol(2));           % log10 uzayındaki değer gerçek BoxConstraint değerine çevrilir
    p.Standardize   = logical(round(sol(3)));% 0-1 arası değer yuvarlanıp true/false standardizasyon değerine çevrilir

end