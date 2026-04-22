clear; clc; close all;
%%
data_diabet = table2array(diabetes);
[Egitim, Egitimc, Test, Testc] = orneklem(data_diabet);

% ABC ile en iyi SVM hiperparametrelerini bul
[bestParams, bestCVError, curve] = SVM_ABC(Egitim, Egitimc);

% En iyi parametrelerle final modeli kur
classificationSVM = fitcsvm( ...
    Egitim, ...
    Egitimc, ...
    'KernelFunction', 'gaussian', ...
    'KernelScale', bestParams.KernelScale, ...
    'BoxConstraint', bestParams.BoxConstraint, ...
    'Standardize', bestParams.Standardize, ...
    'ClassNames', [0;1]);

% Test tahmini
Test_tahmin_SVM = predict(classificationSVM, Test);

% Test doğruluğu
dogruluk = mean(Test_tahmin_SVM == Testc);

fprintf('En iyi CV hatasi      : %.6f\n', bestCVError);
fprintf('En iyi KernelScale    : %.6f\n', bestParams.KernelScale);
fprintf('En iyi BoxConstraint  : %.6f\n', bestParams.BoxConstraint);
fprintf('En iyi Standardize    : %d\n', bestParams.Standardize);
fprintf('Test dogrulugu        : %.6f\n', dogruluk);

% ABC yakınsama eğrisi
figure;
plot(curve, 'LineWidth', 2);
grid on;
xlabel('Iterasyon');
ylabel('En iyi CV hatasi');
title('ABC - Yakinama Egrisi');

% Karışıklık matrisi
figure;
confusionchart(Testc, Test_tahmin_SVM);
title('SVM - Test Karisiklik Matrisi');