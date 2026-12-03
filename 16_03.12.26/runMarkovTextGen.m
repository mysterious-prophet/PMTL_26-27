function runMarkovTextGen()
    % synthetic technical corpus and write to file
    corpus = [
        "the matrix is invertible if the determinant is nonzero and the eigenvalues are nonzero " + ...
        "the eigenvalues of a symmetric matrix are always real numbers and the eigenvectors are orthogonal " + ...
        "if the matrix is orthogonal then the transpose is equal to the inverse of the matrix " + ...
        "a stochastic matrix has rows that sum to one and the dominant eigenvalue is equal to one"
    ];
    writelines(corpus, 'math_corpus.txt');
    
    % init model
    model = MarkovTextModel();
    model.trainFromFile('math_corpus.txt');
    
    % generate a 25 word sentence starting with "the matrix"
    generated_text = model.generateText("the", "matrix", 25);
    fprintf('\nGenerated Output:\n"%s"\n', generated_text);
end