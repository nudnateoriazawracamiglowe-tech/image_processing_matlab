clc;
clear all;
close all;
%%
mode=1;
% one for region grpowing manually selected , 2 for clustering
% automatically done 
Y = imread("osteosarcoma-femur-4.jpg");
YY = im2gray(Y);
YY = im2double(YY);
%skraczacz obrazow przekopiowany bo działa z thresholdingu
%%
%clustering 
%kmeans
%%
%%YY = imgaussfilt(YY, 2);
mask = zeros(size(YY));
%%imhist(YY);
%filtrgaussa któy ma niby noise usuwać
%%
imshow(YY);
seed = ginput(1);
seed = round(seed);
temp = seed(1);
seed(1) = seed(2);
seed(2) = temp;
seed;
seedIntensity = YY(seed(1), seed(2));
threshold = 0.2;
imshow(YY, [])
hold on
plot(seed(1), seed(2), 'r+');
%szukamy sida pół ręcznie 
%%
%clustering zamiast regiongrowing zautomatyzowany 
 if mode==1;
queue = seed; %zmieniamy aby było łatwiej

while ~isempty(queue)
    currentPixel = queue(1,:);
    queue(1,:) = [];
    currentRow = currentPixel(1);
    currentCol = currentPixel(2);
    if mask(currentRow, currentCol) == 1
        continue
    end
    mask(currentRow, currentCol) = 1;
    neighbors = [
        currentRow-1, currentCol;
        currentRow+1, currentCol;
        currentRow, currentCol-1;
        currentRow, currentCol+1];
    for i = 1:size(neighbors,1)
        neighborRow = neighbors(i,1);
        neighborCol = neighbors(i,2);
        if neighborRow < 1 || neighborRow > size(YY,1) || neighborCol < 1 || neighborCol > size(YY,2)
            continue
        end
        if mask(neighborRow, neighborCol) == 1
            continue
        end
        if abs(YY(neighborRow, neighborCol) - seedIntensity) <= threshold
            queue = [queue; neighborRow, neighborCol];
        end
    end
end
 end
%%main rg loop
%%
close all;
[labeledImage, numComponents] = bwlabel(mask, 4);
stats = regionprops(labeledImage, 'Area');
areas = [stats.Area];
minSize = 50;

for k = 1:numComponents
    if areas(k) < minSize
        mask(labeledImage == k) = 0;
    end
end %postprocessing
%%
% mask = imfill(mask, 'holes');
imshow(YY, [])
hold on
visboundaries(mask, 'Color', 'r')
%finalmaskdisplayS
%%
%imshow(mask,[]);
%%
imdilate(mask,ones(3,3));
%B= bwareaopen(mask,250);
%B=imfill(mask,4,'holes');
imshow(B);
%%
S=regionprops(B,'area')