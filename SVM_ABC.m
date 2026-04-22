function [bestParams, bestCost, curve] = SVM_ABC(Egitim, Egitimc)

    rng('default');

    % ABC ayarlari
    SN = 20;          % besin kaynagi sayisi
    maxCycle = 40;    % iterasyon sayisi
    limit = 10;       % terk etme limiti
    D = 3;            % hiperparametre boyutu

    % Arama uzayi
    % x(1) = log10(KernelScale)   => [10^-2, 10^2]
    % x(2) = log10(BoxConstraint) => [10^-2, 10^2]
    % x(3) = Standardize          => [0,1] sonra round
    lb = [-2, -2, 0];
    ub = [ 2,  2, 1];

    % Baslangic populasyonu
    Foods = rand(SN, D) .* (ub - lb) + lb;
    Costs = zeros(SN,1);
    trial = zeros(SN,1);

    for i = 1:SN
        Costs(i) = objectiveFunction(Foods(i,:), Egitim, Egitimc);
    end

    [bestCost, bestIndex] = min(Costs);
    bestSol = Foods(bestIndex,:);
    curve = zeros(maxCycle,1);

    for iter = 1:maxCycle

        % ---- Employed Bees ----
        for i = 1:SN
            k = randi(SN);
            while k == i
                k = randi(SN);
            end

            j = randi(D);
            phi = -1 + 2*rand;

            candidate = Foods(i,:);
            candidate(j) = Foods(i,j) + phi * (Foods(i,j) - Foods(k,j));

            % sinir kontrolu
            candidate = max(candidate, lb);
            candidate = min(candidate, ub);

            candidateCost = objectiveFunction(candidate, Egitim, Egitimc);

            if candidateCost < Costs(i)
                Foods(i,:) = candidate;
                Costs(i) = candidateCost;
                trial(i) = 0;
            else
                trial(i) = trial(i) + 1;
            end
        end

        % ---- Onlooker Bees ----
        fitness = 1 ./ (1 + Costs);
        prob = fitness / sum(fitness);

        i = 1;
        t = 0;
        while t < SN
            if rand < prob(i)
                t = t + 1;

                k = randi(SN);
                while k == i
                    k = randi(SN);
                end

                j = randi(D);
                phi = -1 + 2*rand;

                candidate = Foods(i,:);
                candidate(j) = Foods(i,j) + phi * (Foods(i,j) - Foods(k,j));

                candidate = max(candidate, lb);
                candidate = min(candidate, ub);

                candidateCost = objectiveFunction(candidate, Egitim, Egitimc);

                if candidateCost < Costs(i)
                    Foods(i,:) = candidate;
                    Costs(i) = candidateCost;
                    trial(i) = 0;
                else
                    trial(i) = trial(i) + 1;
                end
            end

            i = i + 1;
            if i > SN
                i = 1;
            end
        end

        % ---- Scout Bees ----
        for i = 1:SN
            if trial(i) >= limit
                Foods(i,:) = rand(1,D) .* (ub - lb) + lb;
                Costs(i) = objectiveFunction(Foods(i,:), Egitim, Egitimc);
                trial(i) = 0;
            end
        end

        % en iyi cozum guncelle
        [currentBestCost, currentBestIndex] = min(Costs);
        if currentBestCost < bestCost
            bestCost = currentBestCost;
            bestSol = Foods(currentBestIndex,:);
        end

        curve(iter) = bestCost;
        fprintf('Iterasyon %d | En iyi CV hatasi = %.6f\n', iter, bestCost);
    end

    bestParams = decodeSolution(bestSol);

end


function cost = objectiveFunction(sol, Egitim, Egitimc)

    p = decodeSolution(sol);

    try
        mdl = fitcsvm( ...
            Egitim, ...
            Egitimc, ...
            'KernelFunction', 'gaussian', ...
            'KernelScale', p.KernelScale, ...
            'BoxConstraint', p.BoxConstraint, ...
            'Standardize', p.Standardize, ...
            'ClassNames', [0;1]);

        cvmdl = crossval(mdl, 'KFold', 5);

        % amac: hatayi minimize etmek
        cost = kfoldLoss(cvmdl);

    catch
        cost = 1; % hata olursa kotu cozum say
    end

end


function p = decodeSolution(sol)

    p.KernelScale   = 10^(sol(1));
    p.BoxConstraint = 10^(sol(2));
    p.Standardize   = logical(round(sol(3)));

end