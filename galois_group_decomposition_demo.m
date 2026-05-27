clc; clear; close all;

%% Demo: group decomposition and solvability
% 用置换群演示：
% S3, S4 的导出列最终到达单位群 -> solvable
% A5 的导出群仍然是 A5 -> non-solvable core

fprintf('\n===== Group decomposition demo =====\n');

%% 1. Generate groups
S3 = symmetric_group(3);
S4 = symmetric_group(4);
S5 = symmetric_group(5);
A5 = alternating_group(5);

fprintf('\nGroup sizes:\n');
fprintf('|S3| = %d\n', size(S3,1));
fprintf('|S4| = %d\n', size(S4,1));
fprintf('|S5| = %d\n', size(S5,1));
fprintf('|A5| = %d\n', size(A5,1));

%% 2. Derived series
groups = {S3, S4, A5};
names  = {'S_3', 'S_4', 'A_5'};

figure('Color','w','Position',[100 100 900 350]);

for gi = 1:numel(groups)
    
    G = groups{gi};
    group_name = names{gi};
    
    fprintf('\n===== Derived series of %s =====\n', group_name);
    
    sizes = [];
    G_current = G;
    
    for step = 0:10
        
        sizes(end+1) = size(G_current,1);
        fprintf('Step %d: size = %d\n', step, size(G_current,1));
        
        if size(G_current,1) == 1
            break;
        end
        
        G_next = commutator_subgroup(G_current);
        
        % 如果不再变化，说明已经卡住
        if same_group(G_next, G_current)
            fprintf('Derived subgroup equals itself. Stop.\n');
            sizes(end+1) = size(G_next,1);
            break;
        end
        
        G_current = G_next;
    end
    
    subplot(1,3,gi);
    plot(0:numel(sizes)-1, sizes, 'ko-', ...
        'LineWidth',2, 'MarkerFaceColor','k');
    xlabel('Derived step');
    ylabel('Group size');
    title(group_name);
    grid on;
end

sgtitle('Solvability via Derived Series', ...
    'FontSize',15,'FontWeight','bold');

%% 3. Extra explanation for A5
fprintf('\nInterpretation:\n');
fprintf('S3 and S4 shrink to the identity group under repeated commutators.\n');
fprintf('This means their symmetry can be decomposed into abelian layers.\n\n');

fprintf('A5 does not shrink: [A5,A5] = A5.\n');
fprintf('This means A5 is non-abelian simple / perfect in this sense.\n');
fprintf('It is the obstruction behind the general quintic not being solvable by radicals.\n');

%% ========================================================================
%% Local functions
%% ========================================================================

function G = symmetric_group(n)
    G = perms(1:n);
end

function A = alternating_group(n)
    G = symmetric_group(n);
    is_even = false(size(G,1),1);
    
    for i = 1:size(G,1)
        is_even(i) = permutation_parity(G(i,:)) == 1;
    end
    
    A = G(is_even,:);
end

function parity = permutation_parity(p)
    % parity = +1 for even, -1 for odd
    inv_count = 0;
    n = numel(p);
    
    for i = 1:n
        for j = i+1:n
            if p(i) > p(j)
                inv_count = inv_count + 1;
            end
        end
    end
    
    parity = (-1)^inv_count;
end

function h = compose_perm(p, q)
    % h = p after q
    % h(i) = p(q(i))
    h = p(q);
end

function pinv = inverse_perm(p)
    pinv = zeros(size(p));
    for i = 1:numel(p)
        pinv(p(i)) = i;
    end
end

function C = commutator_subgroup(G)
    % Generate subgroup from all commutators:
    % [a,b] = a b a^{-1} b^{-1}
    
    n = size(G,2);
    comms = zeros(0,n);
    
    for i = 1:size(G,1)
        a = G(i,:);
        ainv = inverse_perm(a);
        
        for j = 1:size(G,1)
            b = G(j,:);
            binv = inverse_perm(b);
            
            c = compose_perm( ...
                    compose_perm( ...
                        compose_perm(a,b), ...
                    ainv), ...
                binv);
            
            comms(end+1,:) = c;
        end
    end
    
    comms = unique(comms, 'rows');
    
    % Generate subgroup closed under composition
    C = generate_subgroup(comms);
end

function H = generate_subgroup(gens)
    % Closure under composition
    
    n = size(gens,2);
    identity = 1:n;
    
    H = unique([identity; gens], 'rows');
    
    changed = true;
    
    while changed
        old_size = size(H,1);
        new_elems = H;
        
        for i = 1:size(H,1)
            for j = 1:size(H,1)
                h = compose_perm(H(i,:), H(j,:));
                new_elems(end+1,:) = h;
            end
        end
        
        H = unique(new_elems, 'rows');
        changed = size(H,1) > old_size;
    end
end

function tf = same_group(G1, G2)
    G1 = sortrows(G1);
    G2 = sortrows(G2);
    tf = isequal(G1, G2);
end