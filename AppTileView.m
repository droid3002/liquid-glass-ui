#import "AppTileView.h"

@implementation AppTileView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) [self commonSetup];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) [self commonSetup];
    return self;
}

- (instancetype)initWithIconName:(NSString *)iconName title:(NSString *)title {
    self = [super initWithCornerRadius:24 blurStyle:UIBlurEffectStyleSystemUltraThinMaterial];
    if (self) {
        self.iconView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:iconName]];
        self.iconView.translatesAutoresizingMaskIntoConstraints = NO;
        self.iconView.tintColor = UIColor.whiteColor;
        self.iconView.contentMode = UIViewContentModeScaleAspectFit;
        [self addSubview:self.iconView];

        self.titleLabel = [[UILabel alloc] init];
        self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        self.titleLabel.text = title;
        self.titleLabel.textColor = UIColor.whiteColor;
        self.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
        self.titleLabel.textAlignment = NSTextAlignmentCenter;
        self.titleLabel.numberOfLines = 2;
        self.titleLabel.shadowColor = UIColor.blackColor;
        self.titleLabel.shadowOffset = CGSizeMake(0, 1);
        [self addSubview:self.titleLabel];

        [self setNeedsLayout];
    }
    return self;
}

- (void)commonSetup {
    // Default empty tile; real tiles are created via initWithIconName:title:
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;
    CGFloat iconSize = MIN(w, h) * 0.42;
    self.iconView.frame = CGRectMake((w - iconSize) / 2.0,
                                     (h - iconSize) / 2.0 - 8,
                                     iconSize, iconSize);
    self.titleLabel.frame = CGRectMake(6, (h - iconSize) / 2.0 + iconSize + 6,
                                       w - 12, 26);
}

@end
