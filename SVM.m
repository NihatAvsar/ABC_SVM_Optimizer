classificationSVM = fitcsvm(...              % SVM sınıflandırma modelini eğitir
    Egitim, ...                              % Eğitim verilerinin özelliklerini kullanır
    Egitimc, ...                             % Eğitim verilerinin sınıf/etiket değerlerini kullanır
    'KernelFunction', 'gaussian', ...        % Kernel fonksiyonu olarak Gaussian/RBF seçilir
    'PolynomialOrder', [], ...               % Gaussian kernelde polinom derecesi kullanılmadığı için boş bırakılır
    'KernelScale', 11, ...                   % Gaussian kernelin ölçek parametresi 11 olarak belirlenir
    'BoxConstraint', 1, ...                  % SVM ceza parametresi 1 olarak belirlenir
    'Standardize', true, ...                 % Veriler standartlaştırılır
    'ClassNames', [0;1]);                    % Sınıf etiketlerinin 0 ve 1 olduğu belirtilir

Test_tahmin_SVM = predict(classificationSVM, Test);  
% Eğitilen SVM modeli ile test verileri üzerinde tahmin yapılır

plotconfusion(Test_tahmin_SVM', Testc');     
% Tahmin edilen sınıflar ile gerçek sınıflar karşılaştırılarak karışıklık matrisi çizilir
% Transpoz alma işlemi için ' işareti kullanılır

rng('default')                               % Rastgele sayı üreticisini varsayılan ayara getirir